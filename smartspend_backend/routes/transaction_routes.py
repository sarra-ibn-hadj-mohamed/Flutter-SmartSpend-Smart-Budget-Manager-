from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from extensions import db
from models.transaction import Transaction
from ml.classifier import classify_transaction
from datetime import date, datetime

tx_bp = Blueprint("transactions", __name__, url_prefix="/transactions")


@tx_bp.route("/", methods=["GET"])
@jwt_required()
def get_transactions():
    user_id  = int(get_jwt_identity())
    category = request.args.get("category")
    month    = request.args.get("month")   # format YYYY-MM

    query = Transaction.query.filter_by(user_id=user_id)

    if category:
        query = query.filter_by(category=category)
    if month:
        year, m = month.split("-")
        query = query.filter(
            db.extract("year",  Transaction.date) == int(year),
            db.extract("month", Transaction.date) == int(m)
        )

    transactions = query.order_by(Transaction.date.desc()).all()
    return jsonify([t.to_dict() for t in transactions]), 200


@tx_bp.route("/", methods=["POST"])
@jwt_required()
def add_transaction():
    user_id = int(get_jwt_identity())
    data    = request.get_json()

    required = ["label", "amount", "type"]
    for field in required:
        if not data.get(field):
            return jsonify({"error": f"Le champ '{field}' est obligatoire."}), 400

    if data["type"] not in ["expense", "income"]:
        return jsonify({"error": "Le type doit être 'expense' ou 'income'."}), 400

    # Auto-classification si pas de catégorie fournie
    category   = data.get("category")
    confidence = 1.0
    if not category:
        category, confidence = classify_transaction(data["label"])

    tx_date = datetime.strptime(data["date"], "%Y-%m-%d").date() if data.get("date") else date.today()

    transaction = Transaction(
        user_id=user_id,
        label=data["label"],
        amount=float(data["amount"]),
        type=data["type"],
        category=category,
        date=tx_date
    )
    db.session.add(transaction)
    db.session.commit()

    return jsonify({
        "transaction": transaction.to_dict(),
        "category":    category,
        "confidence":  confidence
    }), 201


@tx_bp.route("/<int:tx_id>", methods=["PUT"])
@jwt_required()
def update_transaction(tx_id):
    user_id = int(get_jwt_identity())
    tx = Transaction.query.filter_by(id=tx_id, user_id=user_id).first_or_404()
    data = request.get_json()

    if "label"    in data: tx.label    = data["label"]
    if "amount"   in data: tx.amount   = float(data["amount"])
    if "type"     in data: tx.type     = data["type"]
    if "category" in data: tx.category = data["category"]
    if "date"     in data: tx.date     = datetime.strptime(data["date"], "%Y-%m-%d").date()

    db.session.commit()
    return jsonify(tx.to_dict()), 200


@tx_bp.route("/<int:tx_id>", methods=["DELETE"])
@jwt_required()
def delete_transaction(tx_id):
    user_id = int(get_jwt_identity())
    tx = Transaction.query.filter_by(id=tx_id, user_id=user_id).first_or_404()
    db.session.delete(tx)
    db.session.commit()
    return jsonify({"message": "Transaction supprimée."}), 200


@tx_bp.route("/classify", methods=["POST"])
@jwt_required()
def classify():
    data = request.get_json()
    label = data.get("label", "")
    if not label:
        return jsonify({"error": "Le libellé est requis."}), 400

    category, confidence = classify_transaction(label)
    return jsonify({
        "category":   category,
        "confidence": confidence
    }), 200
