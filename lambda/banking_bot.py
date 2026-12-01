import decimal
import json
import random

def random_num():
    return decimal.Decimal(random.randrange(1000, 50000)) / 100

def get_slots(intent_request):
    return intent_request["sessionState"]["intent"]["slots"]

def get_slot(intent_request, slot_name):
    slots = get_slots(intent_request)
    if slots is not None and slot_name in slots and slots[slot_name] is not None:
        return slots[slot_name]["value"]["interpretedValue"]
    return None

def get_session_attributes(intent_request):
    session_state = intent_request["sessionState"]
    return session_state.get("sessionAttributes", {})

def close(intent_request, session_attributes, fulfillment_state, message):
    intent_request["sessionState"]["intent"]["state"] = fulfillment_state
    return {
        "sessionState": {
            "sessionAttributes": session_attributes,
            "dialogAction": {"type": "Close"},
            "intent": intent_request["sessionState"]["intent"],
            "activeContexts": intent_request["sessionState"].get("activeContexts", []),
        },
        "messages": [message],
        "sessionId": intent_request["sessionId"],
        "requestAttributes": intent_request.get("requestAttributes"),
    }

def check_balance(intent_request):
    session_attributes = get_session_attributes(intent_request)
    account_type = get_slot(intent_request, "accountType")
    balance = str(random_num())
    text = f"Thank you. The balance on your {account_type} account is ${balance} dollars."
    message = {"contentType": "PlainText", "content": text}
    return close(intent_request, session_attributes, "Fulfilled", message)

def transfer_funds(intent_request):
    session_attributes = get_session_attributes(intent_request)
    source = get_slot(intent_request, "sourceAccountType")
    target = get_slot(intent_request, "targetAccountType")
    amount = get_slot(intent_request, "transferAmount")
    text = f"Your transfer of ${amount} from {source} to {target} is complete!"
    message = {"contentType": "PlainText", "content": text}
    return close(intent_request, session_attributes, "Fulfilled", message)

def dispatch(intent_request):
    intent_name = intent_request["sessionState"]["intent"]["name"]
    if intent_name in ("CheckBalance", "FollowupCheckBalance"):
        return check_balance(intent_request)
    if intent_name == "TransferFunds":
        return transfer_funds(intent_request)
    raise Exception(f"Intent with name {intent_name} not supported")

def lambda_handler(event, context):
    return dispatch(event)
