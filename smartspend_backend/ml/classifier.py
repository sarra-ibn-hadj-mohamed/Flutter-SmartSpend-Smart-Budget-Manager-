"""
Classificateur de transactions.
Charge le modèle .pkl et prédit la catégorie d'un libellé.
"""
import os
import joblib

_pipeline = None
MODEL_PATH = os.path.join(os.path.dirname(__file__), "models", "classifier.pkl")

# Mots-clés fallback si le modèle n'est pas encore entraîné
KEYWORD_RULES = {
    "Alimentation": ["carrefour", "monoprix", "géant", "supermarché", "épicerie", "restaurant",
                     "pizza", "burger", "café", "boulangerie", "boucherie", "market", "aziza",
                     "uber eats", "glovo", "jumbo", "spar", "mabrouk"],
    "Transport":    ["uber", "bolt", "taxi", "bus", "essence", "carburant", "station", "parking",
                     "péage", "train", "avion", "vélo", "trottinette", "louage", "diesel"],
    "Santé":        ["pharmacie", "médecin", "clinique", "laboratoire", "dentiste", "analyse",
                     "radiographie", "kiné", "ophtalmologue", "mutuelle", "vaccin", "hopital"],
    "Loisirs":      ["netflix", "spotify", "disney", "cinema", "jeu", "sport", "gym", "piscine",
                     "concert", "voyage", "bowling", "escape", "youtube", "amazon prime"],
    "Logement":     ["loyer", "électricité", "steg", "eau", "sonede", "internet", "topnet",
                     "ooredoo", "gaz", "syndic", "meuble", "ikea", "plomberie"],
    "Vêtements":    ["zara", "h&m", "bershka", "pull&bear", "nike", "adidas", "chaussure",
                     "robe", "veste", "jean", "mango", "tenue", "habit"],
    "Éducation":    ["école", "université", "cours", "formation", "livre", "udemy", "coursera",
                     "scolaire", "fournitures", "certification", "soutien", "linkedin learning"],
}


def _load_model():
    global _pipeline
    if _pipeline is None and os.path.exists(MODEL_PATH):
        _pipeline = joblib.load(MODEL_PATH)
    return _pipeline


def _keyword_fallback(label: str) -> str:
    label_lower = label.lower()
    for category, keywords in KEYWORD_RULES.items():
        if any(kw in label_lower for kw in keywords):
            return category
    return "Divers"


def classify_transaction(label: str) -> tuple[str, float]:
    """
    Retourne (category, confidence).
    Utilise le modèle ML si disponible, sinon les règles de mots-clés.
    """
    model = _load_model()

    if model is not None:
        proba      = model.predict_proba([label])[0]
        max_proba  = float(max(proba))
        predicted  = model.classes_[proba.argmax()]

        if max_proba >= 0.5:
            return predicted, round(max_proba, 3)
        else:
            # Confiance trop faible → fallback mots-clés
            return _keyword_fallback(label), round(max_proba, 3)
    else:
        # Modèle pas encore entraîné → règles seules
        return _keyword_fallback(label), 0.75
