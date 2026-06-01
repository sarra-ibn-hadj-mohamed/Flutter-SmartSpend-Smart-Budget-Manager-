"""
Script d'entraînement du classificateur TF-IDF + Naive Bayes.
Exécuter une seule fois : python ml/train.py
"""
import os
import joblib
from sklearn.pipeline import Pipeline
from sklearn.feature_extraction.text import TfidfVectorizer
from sklearn.naive_bayes import MultinomialNB
from sklearn.model_selection import train_test_split
from sklearn.metrics import classification_report, accuracy_score

from dataset import DATA

def train():
    labels   = [label for _, label in DATA]
    texts    = [text  for text, _ in DATA]

    X_train, X_test, y_train, y_test = train_test_split(
        texts, labels, test_size=0.2, random_state=42, stratify=labels
    )

    pipeline = Pipeline([
        ("tfidf", TfidfVectorizer(
            analyzer="word",
            ngram_range=(1, 2),
            min_df=1,
            sublinear_tf=True,
            strip_accents="unicode",
            lowercase=True
        )),
        ("clf", MultinomialNB(alpha=0.1))
    ])

    pipeline.fit(X_train, y_train)

    y_pred   = pipeline.predict(X_test)
    accuracy = accuracy_score(y_test, y_pred)
    print(f"\n✅ Accuracy : {accuracy * 100:.1f}%")
    print("\n" + classification_report(y_test, y_pred))

    # Sauvegarde
    os.makedirs("models", exist_ok=True)
    joblib.dump(pipeline, "models/classifier.pkl")
    print("✅ Modèle sauvegardé dans ml/models/classifier.pkl")


if __name__ == "__main__":
    train()
