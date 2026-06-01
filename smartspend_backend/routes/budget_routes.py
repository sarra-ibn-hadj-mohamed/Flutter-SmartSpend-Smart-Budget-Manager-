from flask import Blueprint, request, jsonify
from flask_jwt_extended import jwt_required, get_jwt_identity
from extensions import db
from models.budget import Budget, BudgetCategory
from models.transaction import Transaction
from datetime import datetime

budget_bp = Blueprint("budget", __name__, url_prefix="/budget")


def current_month():
    return datetime.utcnow().strftime("%Y-%m")


def get_or_create_budget(user_id, month):
    budget = Budget.query.filter_by(user_id=user_id, month=month).first()
    return budget


# ── GET /budget/ ── récupérer budget du mois courant
@budget_bp.route("/", methods=["GET"])
@jwt_required()
def get_budget():
    user_id = int(get_jwt_identity())
    month   = request.args.get("month", current_month())
    budget  = Budget.query.filter_by(user_id=user_id, month=month).first()

    if not budget:
        return jsonify({"message": "Aucun budget défini pour ce mois.", "budget": None}), 200

    return jsonify(budget.to_dict()), 200


# ── POST /budget/ ── définir le budget global mensuel
@budget_bp.route("/", methods=["POST"])
@jwt_required()
def set_budget():
    user_id = int(get_jwt_identity())
    data    = request.get_json()

    if not data.get("global_amount"):
        return jsonify({"error": "Le montant global est requis."}), 400

    month  = data.get("month", current_month())
    budget = Budget.query.filter_by(user_id=user_id, month=month).first()

    if budget:
        budget.global_amount = float(data["global_amount"])
    else:
        budget = Budget(
            user_id=user_id,
            global_amount=float(data["global_amount"]),
            month=month
        )
        db.session.add(budget)

    db.session.commit()
    return jsonify(budget.to_dict()), 200


# ── POST /budget/categories ── définir les budgets par catégorie
@budget_bp.route("/categories", methods=["POST"])
@jwt_required()
def set_category_budgets():
    user_id = int(get_jwt_identity())
    data    = request.get_json()
    month   = data.get("month", current_month())

    budget = Budget.query.filter_by(user_id=user_id, month=month).first()
    if not budget:
        return jsonify({"error": "Définissez d'abord un budget global pour ce mois."}), 404

    # data["categories"] = [{"category": "Alimentation", "limit_amount": 400}, ...]
    categories = data.get("categories", [])
    if not categories:
        return jsonify({"error": "La liste des catégories est requise."}), 400

    for cat_data in categories:
        cat_name = cat_data.get("category")
        limit    = cat_data.get("limit_amount")
        if not cat_name or limit is None:
            continue
        existing = BudgetCategory.query.filter_by(budget_id=budget.id, category=cat_name).first()
        if existing:
            existing.limit_amount = float(limit)
        else:
            new_cat = BudgetCategory(budget_id=budget.id, category=cat_name, limit_amount=float(limit))
            db.session.add(new_cat)

    db.session.commit()
    return jsonify(budget.to_dict()), 200


# ── PUT /budget/categories/<id> ── modifier un budget catégorie
@budget_bp.route("/categories/<int:cat_id>", methods=["PUT"])
@jwt_required()
def update_category_budget(cat_id):
    user_id  = int(get_jwt_identity())
    cat      = BudgetCategory.query.get_or_404(cat_id)

    # Vérifier que ce budget appartient à l'utilisateur
    if cat.budget.user_id != user_id:
        return jsonify({"error": "Accès refusé."}), 403

    data = request.get_json()
    if "limit_amount" in data:
        cat.limit_amount = float(data["limit_amount"])

    db.session.commit()
    return jsonify(cat.to_dict()), 200


# ── POST /budget/check ── vérifier dépassement après une transaction
@budget_bp.route("/check", methods=["POST"])
@jwt_required()
def check_budget():
    user_id  = int(get_jwt_identity())
    data     = request.get_json()
    category = data.get("category")
    month    = data.get("month", current_month())

    if not category:
        return jsonify({"error": "La catégorie est requise."}), 400

    budget = Budget.query.filter_by(user_id=user_id, month=month).first()
    if not budget:
        return jsonify({"message": "Aucun budget défini pour ce mois.", "is_warning": False, "is_exceeded": False}), 200

    cat_budget = BudgetCategory.query.filter_by(budget_id=budget.id, category=category).first()
    if not cat_budget:
        return jsonify({"message": "Aucun budget défini pour cette catégorie.", "is_warning": False, "is_exceeded": False}), 200

    # Calcul du total dépensé pour cette catégorie ce mois
    year, m = month.split("-")
    total_spent = db.session.query(db.func.sum(Transaction.amount)).filter(
        Transaction.user_id  == user_id,
        Transaction.category == category,
        Transaction.type     == "expense",
        db.extract("year",  Transaction.date) == int(year),
        db.extract("month", Transaction.date) == int(m)
    ).scalar() or 0.0

    limit      = cat_budget.limit_amount
    percentage = round((total_spent / limit) * 100, 1) if limit > 0 else 0

    is_warning  = percentage >= 80
    is_exceeded = percentage >= 100

    message = None
    if is_exceeded:
        message = f"Budget {category} dépassé ! ({total_spent:.1f} / {limit:.1f} TND)"
    elif is_warning:
        message = f"Vous avez consommé {percentage}% de votre budget {category}."

    return jsonify({
        "category":    category,
        "spent":       round(total_spent, 2),
        "limit":       limit,
        "percentage":  percentage,
        "is_warning":  is_warning,
        "is_exceeded": is_exceeded,
        "message":     message
    }), 200


# ── GET /budget/status ── état de toutes les catégories
@budget_bp.route("/status", methods=["GET"])
@jwt_required()
def budget_status():
    user_id = int(get_jwt_identity())
    month   = request.args.get("month", current_month())

    budget = Budget.query.filter_by(user_id=user_id, month=month).first()
    if not budget:
        return jsonify({"month": month, "global_budget": 0, "total_spent": 0, "remaining": 0, "categories": []}), 200

    year, m = month.split("-")
    result = []

    for cat_budget in budget.categories:
        total_spent = db.session.query(db.func.sum(Transaction.amount)).filter(
            Transaction.user_id  == user_id,
            Transaction.category == cat_budget.category,
            Transaction.type     == "expense",
            db.extract("year",  Transaction.date) == int(year),
            db.extract("month", Transaction.date) == int(m)
        ).scalar() or 0.0

        limit      = cat_budget.limit_amount
        percentage = round((total_spent / limit) * 100, 1) if limit > 0 else 0

        result.append({
            "id":          cat_budget.id,
            "category":    cat_budget.category,
            "limit_amount": cat_budget.limit_amount,
            "spent":       round(total_spent, 2),
            "limit":       limit,
            "percentage":  percentage,
            "is_warning":  percentage >= 80,
            "is_exceeded": percentage >= 100
        })

    # Total global
    total_all_expenses = db.session.query(db.func.sum(Transaction.amount)).filter(
        Transaction.user_id == user_id,
        Transaction.type    == "expense",
        db.extract("year",  Transaction.date) == int(year),
        db.extract("month", Transaction.date) == int(m)
    ).scalar() or 0.0

    return jsonify({
        "month":          month,
        "global_budget":  budget.global_amount,
        "total_spent":    round(total_all_expenses, 2),
        "remaining":      round(budget.global_amount - total_all_expenses, 2),
        "categories":     result
    }), 200
