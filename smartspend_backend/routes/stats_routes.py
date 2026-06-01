from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from extensions import db
from models.transaction import Transaction
from datetime import datetime

stats_bp = Blueprint("stats", __name__, url_prefix="/stats")


def current_month():
    return datetime.utcnow().strftime("%Y-%m")


@stats_bp.route("/summary", methods=["GET"])
@jwt_required()
def summary():
    user_id = int(get_jwt_identity())
    month   = request.args.get("month", current_month())
    year, m = month.split("-")

    expenses = db.session.query(db.func.sum(Transaction.amount)).filter(
        Transaction.user_id == user_id,
        Transaction.type    == "expense",
        db.extract("year",  Transaction.date) == int(year),
        db.extract("month", Transaction.date) == int(m)
    ).scalar() or 0.0

    incomes = db.session.query(db.func.sum(Transaction.amount)).filter(
        Transaction.user_id == user_id,
        Transaction.type    == "income",
        db.extract("year",  Transaction.date) == int(year),
        db.extract("month", Transaction.date) == int(m)
    ).scalar() or 0.0

    return jsonify({
        "month":    month,
        "income":   round(incomes, 2),
        "expenses": round(expenses, 2),
        "balance":  round(incomes - expenses, 2)
    }), 200


@stats_bp.route("/by-category", methods=["GET"])
@jwt_required()
def by_category():
    user_id = int(get_jwt_identity())
    month   = request.args.get("month", current_month())
    year, m = month.split("-")

    rows = db.session.query(
        Transaction.category,
        db.func.sum(Transaction.amount).label("total")
    ).filter(
        Transaction.user_id == user_id,
        Transaction.type    == "expense",
        db.extract("year",  Transaction.date) == int(year),
        db.extract("month", Transaction.date) == int(m)
    ).group_by(Transaction.category).all()

    result = [{"category": r.category or "Divers", "total": round(r.total, 2)} for r in rows]
    result.sort(key=lambda x: x["total"], reverse=True)

    return jsonify(result), 200


@stats_bp.route("/monthly", methods=["GET"])
@jwt_required()
def monthly():
    """Dépenses des 6 derniers mois — pour le line chart."""
    user_id = int(get_jwt_identity())

    rows = db.session.query(
        db.extract("year",  Transaction.date).label("year"),
        db.extract("month", Transaction.date).label("month"),
        db.func.sum(Transaction.amount).label("total")
    ).filter(
        Transaction.user_id == user_id,
        Transaction.type    == "expense"
    ).group_by("year", "month").order_by("year", "month").all()

    result = [{"month": f"{int(r.year):04d}-{int(r.month):02d}", "total": round(r.total, 2)} for r in rows]
    return jsonify(result[-6:]), 200   # 6 derniers mois seulement
