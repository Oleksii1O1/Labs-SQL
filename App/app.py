import os
import sys

sys.path.insert(0, os.path.abspath(os.path.dirname(__file__)))

from my_project import create_app, db, load_config
from my_project.auth.domain import Agency

app = create_app()


def init_db():
    with app.app_context():
        db.create_all()
        if Agency.query.count() == 0:
            from seed_data import seed
            seed()


if __name__ == '__main__':
    init_db()

    config = load_config()
    server_cfg = config.get('server', {})
    host = server_cfg.get('host', '127.0.0.1')
    port = int(server_cfg.get('port', 5000))
    debug = bool(server_cfg.get('debug', True))

    print(f"Starting Flask server on http://{host}:{port} ...")
    app.run(host=host, port=port, debug=debug)
