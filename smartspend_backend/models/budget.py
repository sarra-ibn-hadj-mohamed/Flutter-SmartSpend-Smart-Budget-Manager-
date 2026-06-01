from extensions import db
from datetime import datetime

class Budget(db.Model):
    __tablename__ = "budgets"

    id            = db.Column(db.Integer, primary_key=True, autoincrement=True)
    user_id       = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    global_amount = db.Column(db.Float, nullable=False)
    month         = db.Column(db.String(7), nullable=False)   # format: 'YYYY-MM'
    created_at    = db.Column(db.DateTime, default=datetime.utcnow)

    categories = db.relationship("BudgetCategory", backref="budget", lazy=True, cascade="all, delete-orphan")

    def to_dict(self):
        return {
            "id":            self.id,
            "user_id":       self.user_id,
            "global_amount": self.global_amount,
            "month":         self.month,
            "categories":    [c.to_dict() for c in self.categories]
        }


class BudgetCategory(db.Model):
    __tablename__ = "budget_categories"

    id           = db.Column(db.Integer, primary_key=True, autoincrement=True)
    budget_id    = db.Column(db.Integer, db.ForeignKey("budgets.id"), nullable=False)
    category     = db.Column(db.String(100), nullable=False)
    limit_amount = db.Column(db.Float, nullable=False)

    def to_dict(self):
        return {
            "id":           self.id,
            "budget_id":    self.budget_id,
            "category":     self.category,
            "limit_amount": self.limit_amount
        }
