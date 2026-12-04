import os
import yaml
from flask import Flask
from flask_sqlalchemy import SQLAlchemy
from sqlalchemy import text

db = SQLAlchemy()


def load_config(config_path=None):
    if not config_path:
        base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
        config_path = os.path.join(base_dir, "config", "app.yml")

    if os.path.exists(config_path):
        with open(config_path, "r", encoding="utf-8") as f:
            return yaml.safe_load(f)
    return {}


def create_app(config_path=None, test_config=None):
    app = Flask(__name__)

    cfg = load_config(config_path)

    if test_config:
        app.config.update(test_config)
    else:
        db_cfg = cfg.get("database", {})
        db_user = os.environ.get("DB_USER", db_cfg.get("user", "root"))
        db_pass = os.environ.get("DB_PASSWORD", db_cfg.get("password", "rootpassword"))
        db_host = os.environ.get("DB_HOST", db_cfg.get("host", "localhost"))
        db_port = os.environ.get("DB_PORT", db_cfg.get("port", 3306))
        db_name = os.environ.get("DB_NAME", db_cfg.get("name", "animators_db"))

        mysql_uri = f"mysql+pymysql://{db_user}:{db_pass}@{db_host}:{db_port}/{db_name}?charset=utf8mb4"

        if db_cfg.get("fallback_sqlite", False):
            import pymysql
            try:
                conn = pymysql.connect(
                    host=db_host,
                    user=db_user,
                    password=db_pass,
                    port=int(db_port),
                    connect_timeout=2
                )
                conn.close()
                app.config["SQLALCHEMY_DATABASE_URI"] = mysql_uri
            except Exception:
                base_dir = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
                sqlite_path = os.path.join(base_dir, "animators_local.db")
                app.config["SQLALCHEMY_DATABASE_URI"] = f"sqlite:///{sqlite_path}"
        else:
            app.config["SQLALCHEMY_DATABASE_URI"] = mysql_uri

    app.config["SQLALCHEMY_TRACK_MODIFICATIONS"] = False

    db.init_app(app)

    with app.app_context():
        from my_project.auth.route import register_routes
        register_routes(app)
        from my_project.ui.dashboard import ui_bp
        app.register_blueprint(ui_bp)

    return app
