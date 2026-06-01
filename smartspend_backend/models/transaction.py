from extensions import db
from datetime import datetime

class Transaction(db.Model):
    __tablename__ = "transactions"

    id             = db.Column(db.Integer, primary_key=True, autoincrement=True)
    user_id        = db.Column(db.Integer, db.ForeignKey("users.id"), nullable=False)
    label          = db.Column(db.String(255), nullable=False)
    amount         = db.Column(db.Float, nullable=False)
    type           = db.Column(db.String(10), nullable=False)   # 'expense' | 'income'
    category       = db.Column(db.String(100))
    is_anomaly     = db.Column(db.Boolean, default=False)
    anomaly_reason = db.Column(db.String(255))
    date           = db.Column(db.Date, nullable=False, default=datetime.utcnow)
    created_at     = db.Column(db.DateTime, default=datetime.utcnow)

    def to_dict(self):
        return {
            "id":             self.id,
            "user_id":        self.user_id,
            "label":          self.label,
            "amount":         self.amount,
            "type":           self.type,
            "category":       self.category,
            "is_anomaly":     self.is_anomaly,
            "anomaly_reason": self.anomaly_reason,
            "date":           self.date.isoformat() if self.date else None,
            "created_at":     self.created_at.isoformat()
        }
