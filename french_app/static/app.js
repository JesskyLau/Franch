// ===== State =====
let vocabulary = [];
let categories = [];
let levels = [];
let activeLevel = 'beginner';
let activeCategory = null;
let currentView = 'flashcards';

// Flashcard state
let cardIndex = 0;
let filteredWords = [];
let learnedWords = new Set();

// Quiz state
let quizQuestions = [];
let quizIndex = 0;
let quizScore = 0;
let quizAnswered = false;

// ===== Storage =====
function storageKey() {
    return 'french_app_progress_' + activeLevel;
}

function loadProgress() {
    try {
        const data = JSON.parse(localStorage.getItem(storageKey()) || '{}');
        learnedWords = new Set(data.learnedWords || []);
        return {
            streak: data.streak || 0,
            lastStudyDate: data.lastStudyDate || null,
            quizHistory: data.quizHistory || []
        };
    } catch { return { streak: 0, lastStudyDate: null, quizHistory: [] }; }
}

let progress = loadProgress();

function saveProgress() {
    localStorage.setItem(storageKey(), JSON.stringify({
        learnedWords: [...learnedWords],
        streak: progress.streak,
        lastStudyDate: progress.lastStudyDate,
        quizHistory: progress.quizHistory
    }));
}

function updateStreak() {
    const today = new Date().toISOString().split('T')[0];
    if (progress.lastStudyDate === today) return;
    const yesterday = new Date(Date.now() - 86400000).toISOString().split('T')[0];
    if (progress.lastStudyDate === yesterday) {
        progress.streak += 1;
    } else {
        progress.streak = 1;
    }
    progress.lastStudyDate = today;
    saveProgress();
    updateStatsUI();
}

// ===== API =====
async function fetchLevels() {
    const res = await fetch('/api/levels');
    levels = await res.json();
    renderLevels();
}

async function fetchCategories() {
    const res = await fetch('/api/categories?level=' + activeLevel);
    categories = await res.json();
    renderCategories();
}

async function fetchVocabulary(categoryId) {
    let url = '/api/vocabulary?level=' + activeLevel;
    if (categoryId) url += '&category=' + categoryId;
    const res = await fetch(url);
    const data = await res.json();
    vocabulary = Array.isArray(data) ? data : data.words.map(w => ({
        ...w,
        category_id: data.id,
        category_name: data.name,
        level_id: data.level_id || activeLevel
    }));
    filteredWords = [...vocabulary];
    cardIndex = 0;
    renderFlashcard();
    updateCardCounter();
}

// ===== Navigation =====
document.querySelectorAll('.nav-btn').forEach(btn => {
    btn.addEventListener('click', () => {
        document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
        btn.classList.add('active');
        currentView = btn.dataset.view;
        document.querySelectorAll('.view').forEach(v => v.classList.remove('active'));
        document.getElementById(currentView + 'View').classList.add('active');
        if (currentView === 'quiz') setupQuiz();
    });
});

// ===== Levels =====
function renderLevels() {
    const container = document.getElementById('levelList');
    container.innerHTML = '';
    levels.forEach(level => {
        const btn = document.createElement('button');
        btn.className = 'level-btn';
        if (level.id === activeLevel) btn.classList.add('active');
        btn.innerHTML = `<span>${level.name}</span><span class="level-word-count">${level.word_count} 词</span>`;
        btn.addEventListener('click', () => selectLevel(level.id, btn));
        container.appendChild(btn);
    });
}

function selectLevel(levelId, btnEl) {
    activeLevel = levelId;
    activeCategory = null;

    // Update level buttons
    document.querySelectorAll('.level-btn').forEach(b => b.classList.remove('active'));
    btnEl.classList.add('active');

    // Reload progress for this level
    progress = loadProgress();

    // Reload categories and vocabulary
    fetchCategories();
    fetchVocabulary(null);

    // Switch to flashcard view
    document.getElementById('flashcardView').classList.add('active');
    document.getElementById('quizView').classList.remove('active');
    document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
    document.querySelector('[data-view="flashcards"]').classList.add('active');
    currentView = 'flashcards';

    updateStatsUI();
}

// ===== Categories =====
function renderCategories() {
    const container = document.getElementById('categoryList');
    container.innerHTML = '';

    const total = categories.reduce((s, c) => s + c.word_count, 0);
    const allBtn = document.createElement('button');
    allBtn.className = 'cat-btn active';
    allBtn.innerHTML = `<span>全部词汇</span><span class="word-count">${total}</span>`;
    allBtn.addEventListener('click', () => selectCategory(null, allBtn));
    container.appendChild(allBtn);

    categories.forEach(cat => {
        const btn = document.createElement('button');
        btn.className = 'cat-btn';
        btn.innerHTML = `<span>${cat.name}</span><span class="word-count">${cat.word_count}</span>`;
        btn.addEventListener('click', () => selectCategory(cat.id, btn));
        container.appendChild(btn);
    });
}

function selectCategory(catId, btnEl) {
    activeCategory = catId;
    document.querySelectorAll('.cat-btn').forEach(b => b.classList.remove('active'));
    btnEl.classList.add('active');
    fetchVocabulary(catId);
    document.getElementById('flashcardView').classList.add('active');
    document.getElementById('quizView').classList.remove('active');
    document.querySelectorAll('.nav-btn').forEach(b => b.classList.remove('active'));
    document.querySelector('[data-view="flashcards"]').classList.add('active');
    currentView = 'flashcards';
}

// ===== Flashcard =====
function renderFlashcard() {
    if (filteredWords.length === 0) return;
    const word = filteredWords[cardIndex];
    const card = document.getElementById('flashcard');
    card.classList.remove('flipped');
    document.getElementById('cardFrench').textContent = word.french;
    document.getElementById('cardPronunciation').textContent = word.pronunciation;
    document.getElementById('cardChinese').textContent = word.chinese;
    updateCardCounter();
}

function updateCardCounter() {
    document.getElementById('cardCounter').textContent =
        filteredWords.length > 0 ? `${cardIndex + 1} / ${filteredWords.length}` : '0 / 0';
}

document.getElementById('flashcard').addEventListener('click', function(e) {
    if (e.target.closest('#btnSpeak')) return;
    this.classList.toggle('flipped');
});

document.getElementById('btnSpeak').addEventListener('click', function(e) {
    e.stopPropagation();
    const word = filteredWords[cardIndex];
    if (!word) return;
    const utterance = new SpeechSynthesisUtterance(word.french);
    utterance.lang = 'fr-FR';
    utterance.rate = 0.85;
    speechSynthesis.speak(utterance);
});

document.getElementById('btnPrev').addEventListener('click', () => {
    if (filteredWords.length === 0) return;
    cardIndex = (cardIndex - 1 + filteredWords.length) % filteredWords.length;
    document.getElementById('flashcard').classList.remove('flipped');
    renderFlashcard();
});

document.getElementById('btnNext').addEventListener('click', () => {
    if (filteredWords.length === 0) return;
    cardIndex = (cardIndex + 1) % filteredWords.length;
    document.getElementById('flashcard').classList.remove('flipped');
    renderFlashcard();
});

document.getElementById('btnKnow').addEventListener('click', () => {
    const word = filteredWords[cardIndex];
    if (!word) return;
    learnedWords.add(activeLevel + '::' + word.french);
    saveProgress();
    updateStatsUI();
    showToast('已标记为认识: ' + word.french);
    if (filteredWords.length > 0) {
        cardIndex = (cardIndex + 1) % filteredWords.length;
        document.getElementById('flashcard').classList.remove('flipped');
        renderFlashcard();
    }
    updateStreak();
});

document.getElementById('btnDunno').addEventListener('click', () => {
    const word = filteredWords[cardIndex];
    if (!word) return;
    showToast('已加入复习: ' + word.french);
    if (filteredWords.length > 0) {
        cardIndex = (cardIndex + 1) % filteredWords.length;
        document.getElementById('flashcard').classList.remove('flipped');
        renderFlashcard();
    }
    updateStreak();
});

// Keyboard navigation
document.addEventListener('keydown', (e) => {
    if (currentView !== 'flashcards') return;
    if (e.key === 'ArrowLeft') document.getElementById('btnPrev').click();
    if (e.key === 'ArrowRight') document.getElementById('btnNext').click();
    if (e.key === ' ') {
        e.preventDefault();
        document.getElementById('flashcard').classList.toggle('flipped');
    }
});

// ===== Quiz =====
function shuffle(arr) {
    const a = [...arr];
    for (let i = a.length - 1; i > 0; i--) {
        const j = Math.floor(Math.random() * (i + 1));
        [a[i], a[j]] = [a[j], a[i]];
    }
    return a;
}

function setupQuiz() {
    const pool = filteredWords.length > 0 ? filteredWords : [];

    if (pool.length < 4) {
        document.getElementById('quizQuestion').textContent = '词汇不足，至少需要4个单词';
        document.getElementById('quizOptions').innerHTML = '';
        return;
    }

    const selected = shuffle(pool).slice(0, 10);
    quizQuestions = selected.map(word => {
        const distractors = shuffle(pool.filter(w => w.french !== word.french)).slice(0, 3);
        const options = shuffle([word, ...distractors]);
        return {
            question: word.chinese,
            correct: word.french,
            pronunciation: word.pronunciation,
            options: options.map(o => o.french)
        };
    });

    quizIndex = 0;
    quizScore = 0;
    quizAnswered = false;
    document.getElementById('btnStartQuiz').style.display = 'none';
    renderQuizQuestion();
    updateQuizFooter();
}

function renderQuizQuestion() {
    if (quizIndex >= quizQuestions.length) {
        showQuizResult();
        return;
    }
    const q = quizQuestions[quizIndex];
    document.getElementById('quizQuestion').textContent = q.question;
    const container = document.getElementById('quizOptions');
    container.innerHTML = '';
    q.options.forEach(option => {
        const btn = document.createElement('button');
        btn.className = 'quiz-option';
        btn.textContent = option;
        btn.addEventListener('click', () => handleQuizAnswer(btn, option, q.correct));
        container.appendChild(btn);
    });
    quizAnswered = false;
    updateQuizFooter();
}

function handleQuizAnswer(btn, selected, correct) {
    if (quizAnswered) return;
    quizAnswered = true;

    const allBtns = document.querySelectorAll('.quiz-option');
    allBtns.forEach(b => b.disabled = true);

    if (selected === correct) {
        btn.classList.add('correct');
        quizScore++;
        const utterance = new SpeechSynthesisUtterance(correct);
        utterance.lang = 'fr-FR';
        utterance.rate = 0.85;
        speechSynthesis.speak(utterance);
    } else {
        btn.classList.add('wrong');
        allBtns.forEach(b => {
            if (b.textContent === correct) b.classList.add('correct');
        });
    }

    updateQuizFooter();
    updateStreak();

    setTimeout(() => {
        quizIndex++;
        renderQuizQuestion();
    }, 1500);
}

function updateQuizFooter() {
    document.getElementById('quizCounter').textContent =
        quizIndex < quizQuestions.length ? `第 ${quizIndex + 1} / ${quizQuestions.length} 题` : '';
    document.getElementById('quizScore').textContent = `得分: ${quizScore}`;
}

function showQuizResult() {
    const total = quizQuestions.length;
    const pct = Math.round((quizScore / total) * 100);
    const emoji = pct >= 80 ? '🎉' : pct >= 50 ? '👍' : '💪';

    document.getElementById('quizQuestion').textContent = `${emoji} 测验完成！`;
    document.getElementById('quizOptions').innerHTML = `
        <div class="quiz-result">
            <div class="score-big">${quizScore}/${total}</div>
            <div class="score-label">正确率 ${pct}%</div>
            <p style="margin-top:8px;color:var(--text-light)">
                ${pct >= 80 ? '太棒了！Très bien！' : pct >= 50 ? '不错！继续加油！' : '多练习就会进步！'}
            </p>
        </div>
    `;
    document.getElementById('btnStartQuiz').style.display = 'inline-block';

    progress.quizHistory.push({
        date: new Date().toISOString().split('T')[0],
        score: quizScore,
        total: total,
        level: activeLevel
    });
    if (progress.quizHistory.length > 50) progress.quizHistory.shift();
    saveProgress();
}

document.getElementById('btnStartQuiz').addEventListener('click', setupQuiz);

// ===== Stats UI =====
function updateStatsUI() {
    const totalWords = categories.reduce((s, c) => s + c.word_count, 0);
    const allFrenches = filteredWords.map(w => activeLevel + '::' + w.french);
    const learnedCount = allFrenches.filter(w => learnedWords.has(w)).length;

    document.getElementById('statLearned').textContent = Math.min(learnedCount, allFrenches.length);
    document.getElementById('statTotal').textContent = allFrenches.length || totalWords;
    document.getElementById('statStreak').textContent = progress.streak;

    const pct = allFrenches.length > 0 ? (learnedCount / allFrenches.length) * 100 : 0;
    document.getElementById('progressBar').style.width = pct + '%';
}

function showToast(msg) {
    const toast = document.getElementById('toast');
    toast.textContent = msg;
    toast.classList.add('show');
    clearTimeout(toast._timeout);
    toast._timeout = setTimeout(() => toast.classList.remove('show'), 2000);
}

// ===== Init =====
async function init() {
    await fetchLevels();
    await fetchCategories();
    await fetchVocabulary(null);
    updateStatsUI();
}

init();
