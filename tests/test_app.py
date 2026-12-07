import importlib

import boto3
import pytest
from moto import mock_aws


@pytest.fixture
def app(monkeypatch):
    monkeypatch.setenv("AWS_DEFAULT_REGION", "eu-south-2")
    monkeypatch.setenv("AWS_ACCESS_KEY_ID", "test")
    monkeypatch.setenv("AWS_SECRET_ACCESS_KEY", "test")
    monkeypatch.setenv("TABLE_NAME", "visitor-counter")
    with mock_aws():
        boto3.resource("dynamodb").create_table(
            TableName="visitor-counter",
            KeySchema=[{"AttributeName": "id", "KeyType": "HASH"}],
            AttributeDefinitions=[{"AttributeName": "id", "AttributeType": "S"}],
            BillingMode="PAY_PER_REQUEST",
        )
        module = importlib.import_module("app")
        yield importlib.reload(module)


def test_first_visit_returns_one(app):
    assert app.lambda_handler({}, None) == {"visits": 1}


def test_counter_increments(app):
    app.lambda_handler({}, None)
    assert app.lambda_handler({}, None) == {"visits": 2}
