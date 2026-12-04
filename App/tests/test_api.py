import os
import sys
import pytest

sys.path.insert(0, os.path.abspath(os.path.join(os.path.dirname(__file__), '..')))

from my_project import create_app, db
from my_project.auth.domain import (
    Address, Agency, Animator, Specialization,
    Client, HolidayType, OrderStatus, Role,
    PaymentMethod, Order, Payment, OrderAnimator,
    agency_animators, animator_specializations
)
from datetime import date, time


@pytest.fixture
def client():
    test_config = {
        'TESTING': True,
        'SQLALCHEMY_DATABASE_URI': 'sqlite:///:memory:',
        'SQLALCHEMY_TRACK_MODIFICATIONS': False,
    }
    app = create_app(test_config=test_config)

    with app.app_context():
        db.create_all()

        addr = Address(city="Львів", street="вул. Стрийська", building="30А", place_name="Казка")
        db.session.add(addr)

        agency = Agency(name="Веселка", phone="+380321111111", email="info@veselka.ua", city="Львів")
        db.session.add(agency)

        animator = Animator(first_name="Олена", last_name="Коваль", phone="+380501000001", email="olena@mail.ua", hourly_rate=400.0)
        db.session.add(animator)

        spec = Specialization(name="Клоунада")
        db.session.add(spec)

        client_obj = Client(full_name="Петренко Ірина", phone="+380671000001", email="irina@gmail.com")
        db.session.add(client_obj)

        htype = HolidayType(name="День народження")
        db.session.add(htype)

        status = OrderStatus(name="Виконано")
        db.session.add(status)

        role = Role(name="Ведучий")
        db.session.add(role)

        pm = PaymentMethod(name="Готівка")
        db.session.add(pm)

        db.session.commit()

        agency.animators.append(animator)
        animator.specializations.append(spec)
        db.session.commit()

        order = Order(
            agency_id=agency.agency_id,
            client_id=client_obj.client_id,
            holiday_type_id=htype.holiday_type_id,
            address_id=addr.address_id,
            status_id=status.status_id,
            event_date=date(2026, 5, 12),
            start_time=time(14, 0),
            duration_minutes=120,
            total_cost=1500.0
        )
        db.session.add(order)
        db.session.commit()

        payment = Payment(
            order_id=order.order_id,
            method_id=pm.method_id,
            amount=1500.0,
            paid_at=date(2026, 5, 12)
        )
        db.session.add(payment)

        oa = OrderAnimator(
            order_id=order.order_id,
            animator_id=animator.animator_id,
            role_id=role.role_id,
            fee=800.0
        )
        db.session.add(oa)
        db.session.commit()

    with app.test_client() as test_client:
        yield test_client


def test_get_all_agencies(client):
    res = client.get('/api/agencies')
    assert res.status_code == 200
    data = res.get_json()
    assert len(data) >= 1
    assert data[0]['name'] == 'Веселка'


def test_get_agency_by_id(client):
    res = client.get('/api/agencies/1')
    assert res.status_code == 200
    data = res.get_json()
    assert data['name'] == 'Веселка'


def test_create_agency(client):
    new_agency = {
        'name': 'Нова Агенція',
        'phone': '+380509998877',
        'email': 'new@agency.ua',
        'city': 'Київ'
    }
    res = client.post('/api/agencies', json=new_agency)
    assert res.status_code == 201
    data = res.get_json()
    assert data['agency_id'] is not None
    assert data['name'] == 'Нова Агенція'


def test_update_agency(client):
    update_data = {
        'name': 'Веселка Оновлена',
        'city': 'Дніпро'
    }
    res = client.put('/api/agencies/1', json=update_data)
    assert res.status_code == 200
    data = res.get_json()
    assert data['name'] == 'Веселка Оновлена'
    assert data['city'] == 'Дніпро'


def test_delete_agency(client):
    res_create = client.post('/api/agencies', json={
        'name': 'Агенція для видалення',
        'phone': '+380991112233',
        'city': 'Одеса'
    })
    new_id = res_create.get_json()['agency_id']

    res = client.delete(f'/api/agencies/{new_id}')
    assert res.status_code == 200

    res_check = client.get(f'/api/agencies/{new_id}')
    assert res_check.status_code == 404


def test_relationship_m1_agency_orders(client):
    """M:1 relationship test: from agency (1 side) get all orders (M side)."""
    res = client.get('/api/agencies/1/orders')
    assert res.status_code == 200
    orders = res.get_json()
    assert len(orders) >= 1
    assert orders[0]['total_cost'] == 1500.0


def test_relationship_m1_order_payments(client):
    """M:1 relationship test: from order (1 side) get all payments (M side)."""
    res = client.get('/api/orders/1/payments')
    assert res.status_code == 200
    payments = res.get_json()
    assert len(payments) >= 1
    assert payments[0]['amount'] == 1500.0


def test_relationship_mm_agency_animators(client):
    """M:M relationship test: from agency get animators."""
    res = client.get('/api/agencies/1/animators')
    assert res.status_code == 200
    animators = res.get_json()
    assert len(animators) >= 1
    assert animators[0]['first_name'] == 'Олена'


def test_relationship_mm_animator_specializations(client):
    """M:M relationship test: from animator get specializations."""
    res = client.get('/api/animators/1/specializations')
    assert res.status_code == 200
    specs = res.get_json()
    assert len(specs) >= 1
    assert specs[0]['name'] == 'Клоунада'


def test_relationship_mm_order_animators(client):
    """M:M relationship test: from order get assigned animators."""
    res = client.get('/api/orders/1/animators')
    assert res.status_code == 200
    assignments = res.get_json()
    assert len(assignments) >= 1
    assert assignments[0]['role_name'] == 'Ведучий'
    assert assignments[0]['fee'] == 800.0
