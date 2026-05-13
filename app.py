import json
from pathlib import Path
from flask import Flask, render_template, jsonify, request

app = Flask(__name__)

DATA_DIR = Path(__file__).parent / "data"

with open(DATA_DIR / "vocabulary.json", encoding="utf-8") as f:
    VOCABULARY = json.load(f)

DEFAULT_LEVEL = "beginner"


@app.route("/")
def index():
    return render_template("index.html")


@app.route("/api/levels")
def levels():
    result = []
    for level_id, level_data in VOCABULARY.items():
        total = sum(len(cat["words"]) for cat in level_data["categories"].values())
        result.append({
            "id": level_id,
            "name": level_data["name"],
            "word_count": total
        })
    return jsonify(result)


@app.route("/api/categories")
def categories():
    level_id = request.args.get("level", DEFAULT_LEVEL)
    level = VOCABULARY.get(level_id, VOCABULARY[DEFAULT_LEVEL])
    cats = []
    for key, val in level["categories"].items():
        cats.append({
            "id": val["id"],
            "name": val["name"],
            "name_fr": val["name_fr"],
            "word_count": len(val["words"])
        })
    return jsonify(cats)


@app.route("/api/vocabulary")
def vocabulary():
    level_id = request.args.get("level", DEFAULT_LEVEL)
    category_id = request.args.get("category")
    level = VOCABULARY.get(level_id, VOCABULARY[DEFAULT_LEVEL])

    if category_id and category_id in level["categories"]:
        cat = level["categories"][category_id]
        return jsonify({
            "id": cat["id"],
            "name": cat["name"],
            "name_fr": cat["name_fr"],
            "level_id": level_id,
            "words": cat["words"]
        })

    all_words = []
    for cat_key, cat_data in level["categories"].items():
        for word in cat_data["words"]:
            all_words.append({
                **word,
                "category_id": cat_data["id"],
                "category_name": cat_data["name"],
                "level_id": level_id
            })
    return jsonify(all_words)


if __name__ == "__main__":
    app.run(debug=True, host="0.0.0.0", port=5000)
