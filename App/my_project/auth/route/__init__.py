from my_project.auth.route.address_route import address_bp
from my_project.auth.route.agency_route import agency_bp
from my_project.auth.route.animator_route import animator_bp
from my_project.auth.route.specialization_route import specialization_bp
from my_project.auth.route.client_route import client_bp
from my_project.auth.route.holiday_type_route import holiday_type_bp
from my_project.auth.route.order_status_route import order_status_bp
from my_project.auth.route.role_route import role_bp
from my_project.auth.route.payment_method_route import payment_method_bp
from my_project.auth.route.order_route import order_bp
from my_project.auth.route.payment_route import payment_bp


def register_routes(app):
    """Register all modular Blueprints to Flask application."""
    app.register_blueprint(address_bp)
    app.register_blueprint(agency_bp)
    app.register_blueprint(animator_bp)
    app.register_blueprint(specialization_bp)
    app.register_blueprint(client_bp)
    app.register_blueprint(holiday_type_bp)
    app.register_blueprint(order_status_bp)
    app.register_blueprint(role_bp)
    app.register_blueprint(payment_method_bp)
    app.register_blueprint(order_bp)
    app.register_blueprint(payment_bp)
