import json, time, uuid, boto3

state = json.load(open("terraform.tfstate", encoding="utf-8"))["outputs"]
bot_id = state["lex_bot_id"]["value"]
lambda_arn = state["lambda_function_arn"]["value"]

models = boto3.client("lexv2-models", region_name="us-east-1")
runtime = boto3.client("lexv2-runtime", region_name="us-east-1")

print("1. Updating FallbackIntent...", flush=True)
models.update_intent(
    botId=bot_id,
    botVersion="DRAFT",
    localeId="en_US",
    intentId="FALLBCKINT",
    intentName="FallbackIntent",
    parentIntentSignature="AMAZON.FallbackIntent",
    intentClosingSetting={
        "active": True,
        "closingResponse": {
            "messageGroups": [
                {
                    "message": {
                        "plainTextMessage": {
                            "value": "Sorry I am having trouble understanding. Can you describe what you'd like to do in a few words? I can help you find your account balance, transfer funds and make a payment."
                        }
                    },
                    "variations": [
                        {"plainTextMessage": {"value": "Well, please be specific with your questions."}}
                    ],
                }
            ]
        },
    },
)

print("2. Adding slot-referenced utterances & slot priorities...", flush=True)
utts = {
    "CheckBalance": [
        "What's the balance in my account?",
        "Check my account balance",
        "What's the balance in my {accountType} account?",
        "How much do I have in {accountType} ?",
        "I want to check the balance",
        "Can you help me with account balance?",
        "Balance in {accountType}",
    ],
    "FollowupCheckBalance": [
        "How about my {accountType} account?",
        "What about {accountType} ?",
        "And in {accountType} ?",
    ],
    "TransferFunds": [
        "Can I make a transfer?",
        "I want to transfer funds",
        "I'd like to transfer {transferAmount} from {sourceAccountType} to {targetAccountType}",
        "Can I transfer {transferAmount} to my {targetAccountType}",
        "Would you be able to help me with a transfer?",
        "Need to make a transfer",
    ],
}

slot_order = {
    "CheckBalance": ["accountType", "dateOfBirth"],
    "FollowupCheckBalance": ["accountType", "dateOfBirth"],
    "TransferFunds": ["sourceAccountType", "targetAccountType", "transferAmount"],
}

for s in models.list_intents(botId=bot_id, botVersion="DRAFT", localeId="en_US")["intentSummaries"]:
    name = s["intentName"]
    if name in utts:
        d = models.describe_intent(botId=bot_id, botVersion="DRAFT", localeId="en_US", intentId=s["intentId"])
        for k in ("ResponseMetadata", "creationDateTime", "lastUpdatedDateTime"):
            d.pop(k, None)
        d["sampleUtterances"] = [{"utterance": u} for u in utts[name]]
        slots = models.list_slots(botId=bot_id, botVersion="DRAFT", localeId="en_US", intentId=s["intentId"])["slotSummaries"]
        id_by_name = {sl["slotName"]: sl["slotId"] for sl in slots}
        d["slotPriorities"] = [{"priority": i + 1, "slotId": id_by_name[sn]} for i, sn in enumerate(slot_order[name])]
        models.update_intent(**d)

print("3. Attaching BankingBotEnglish Lambda...", flush=True)
models.update_bot_alias(
    botId=bot_id,
    botAliasId="TSTALIASID",
    botAliasName="TestBotAlias",
    botVersion="DRAFT",
    botAliasLocaleSettings={
        "en_US": {
            "enabled": True,
            "codeHookSpecification": {
                "lambdaCodeHook": {
                    "lambdaARN": lambda_arn,
                    "codeHookInterfaceVersion": "1.0",
                }
            },
        }
    },
)

print("4. Building en_US locale...", flush=True)
models.build_bot_locale(botId=bot_id, botVersion="DRAFT", localeId="en_US")
while True:
    desc = models.describe_bot_locale(botId=bot_id, botVersion="DRAFT", localeId="en_US")
    st = desc["botLocaleStatus"]
    print(f"   Build status: {st}", flush=True)
    if st == "Built":
        break
    if st == "Failed":
        raise RuntimeError(f"Build failed: {desc.get('failureReasons')}")
    time.sleep(3)

print("\n5. Testing Live Conversation:", flush=True)
sid = str(uuid.uuid4())
turns = [
    "Hi",
    "What's the balance in my checking account?",
    "1995-05-15",
    "How about my savings account?",
    "I'd like to transfer 250 from amex to visa",
    "yes",
]
for t in turns:
    print(f"USER: {t}", flush=True)
    r = runtime.recognize_text(botId=bot_id, botAliasId="TSTALIASID", localeId="en_US", sessionId=sid, text=t)
    for m in r.get("messages", []):
        print(f"BOT:  {m['content']}", flush=True)
    print("-" * 45, flush=True)
