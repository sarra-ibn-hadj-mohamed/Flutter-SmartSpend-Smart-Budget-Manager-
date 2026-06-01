from flask import Flask, jsonify
from flask_cors import CORS
from config import Config
from extensions import db, jwt, bcrypt


def create_app():
    app = Flask(__name__)
    app.config.from_object(Config)

    # Extensions
    db.init_app(app)
    jwt.init_app(app)
    bcrypt.init_app(app)

    # CORS — autoriser toutes les origines (important pour Flutter Web)
    CORS(app, origins="*", supports_credentials=False,
         allow_headers=["Content-Type", "Authorization"],
         methods=["GET", "POST", "PUT", "DELETE", "OPTIONS"])

    # Blueprints
    from routes.auth_routes        import auth_bp
    from routes.transaction_routes import tx_bp
    from routes.budget_routes      import budget_bp
    from routes.stats_routes       import stats_bp

    app.register_blueprint(auth_bp)
    app.register_blueprint(tx_bp)
    app.register_blueprint(budget_bp)
    app.register_blueprint(stats_bp)

    # Créer les tables si elles n'existent pas
    with app.app_context():
        db.create_all()

    # Gestion des erreurs globale
    @app.errorhandler(404)
    def not_found(e):
        return jsonify({"error": "Ressource introuvable."}), 404

    @app.errorhandler(500)
    def server_error(e):
        return jsonify({"error": "Erreur interne du serveur."}), 500

    @app.route("/health")
    def health():
        return jsonify({"status": "ok", "app": "SmartSpend API"}), 200

    return app


if __name__ == "__main__":
    app = create_app()
    app.run(debug=True, host="0.0.0.0", port=5000)
