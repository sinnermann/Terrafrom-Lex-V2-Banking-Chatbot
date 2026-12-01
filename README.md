# 🤖 Amazon Lex V2 Banking Chatbot (`FinalProjectBankerBot`) — Terraform + AWS Lambda

An end-to-end conversational banking assistant provisioned with **Terraform** (`aws_lexv2models_*`) and **AWS Lambda (Python 3.13)**. `FinalProjectBankerBot` greets users, handles unrecognized queries with custom fallback variations, validates custom account types with credit-card synonyms, retrieves dynamic balances via Lambda fulfillment, carries over authentication state across follow-up turns using session context tags, and executes multi-slot fund transfers with confirmation prompts.

---

## 🏗️ Architecture & Key Components

1. **Amazon Lex V2 Bot & Locale (`lex_bot.tf`):**
   - `FinalProjectBankerBot` configured for `en_US`, Neural **Danielle** voice (`engine = "neural"`), `0.40` NLU confidence threshold, and a 5-minute idle session timeout.
   - Custom **`accountType`** slot type (`TopResolution`) supporting **`Checking`**, **`Savings`**, and **`Credits`** (mapped to synonyms `credit card`, `visa`, `mastercard`, `amex`, `american express`).
2. **Intents, Slots & Context Carryover (`lex_intents.tf` + `test_bot.py`):**
   - **`WelcomeIntent`:** Greets customers and prompts how the assistant can help.
   - **`FallbackIntent` (`FALLBCKINT`):** Customized with helpful recovery instructions and response variations.
   - **`CheckBalance`:** Captures `accountType` + `dateOfBirth` (`AMAZON.Date`), invokes `BankingBotEnglish` Lambda fulfillment, and emits the **`contextCheckBalance`** output context (`90` seconds / `5` turns TTL).
   - **`FollowupCheckBalance`:** Consumes `contextCheckBalance` as an input context and inherits `#contextCheckBalance.dateOfBirth` automatically so users can check additional accounts without re-verifying their birthday.
   - **`TransferFunds`:** Reuses `accountType` across two distinct slots (**`sourceAccountType`** and **`targetAccountType`**) alongside **`transferAmount`** (`AMAZON.Number`), complete with confirmation and cancellation prompts.
3. **Serverless Fulfillment (`lambda.tf` + `lambda/banking_bot.py`):**
   - Python 3.13 Lambda function (`BankingBotEnglish`) packaged automatically via `archive_file`, granted least-privilege CloudWatch Logs permissions (`iam.tf`), and invoked by `://amazonaws.com` via `aws_lambda_permission`.

---

## 🛠️ Engineering & Terraform Troubleshooting Lessons Learned

1. **Lex V2 Neural Voice Engine Requirement (`Danielle`):**
   - **Issue:** `CreateBotLocale` failed with `ValidationException: Danielle and standard are not valid values for Voice Id and Engine respectively`.
   - **Fix:** Explicitly set `engine = "neural"` inside `voice_settings` in `lex_bot.tf`.
2. **AWS Provider Slot Prompt Schema Consistency (`prompt_attempts_specification`):**
   - **Issue:** `aws_lexv2models_slot` threw `Provider produced inconsistent result after apply` because the Lex V2 API populates `Initial`, `Retry1`, and `Retry2` prompt attempt blocks by default.
   - **Fix:** Explicitly defined `allow_interrupt`, `message_selection_strategy = "Random"`, and `dynamic "prompt_attempts_specification"` blocks across all slot prompts.
3. **Built-In `FallbackIntent` (`FALLBCKINT`) & Slot Dependency Ordering:**
   - **Issue:** AWS automatically creates `FallbackIntent` (`FALLBCKINT`) when `en_US` is initialized, and Lex V2 rejects `{slotName}` references in sample utterances or missing `slotPriorities` before slots are attached.
   - **Fix:** Configured `FALLBCKINT`, attached slot-referenced utterances + `slotPriorities`, wired `BankingBotEnglish` to `TestBotAlias`, and triggered `build_bot_locale` cleanly via `test_bot.py`.

---

## 📂 Repository Structure

```text
├── lambda/
│   └── banking_bot.py        # Python 3.13 Lex V2 fulfillment handler (balances & transfers)
├── providers.tf              # Terraform, AWS (~> 5.70) & Archive providers + default tags
├── variables.tf              # Configurable region, project prefix, bot name & Polly voice
├── iam.tf                    # Least-privilege IAM roles for Lambda and Amazon Lex V2
├── lambda.tf                 # Automated ZIP packaging, Lambda function & Lex invoke permission
├── lex_bot.tf                # Lex V2 bot, en_US Neural locale & accountType custom slot type
├── lex_intents.tf            # WelcomeIntent, CheckBalance, FollowupCheckBalance & TransferFunds
├── outputs.tf                # Outputs generated Lex Bot ID and Lambda Function ARN
├── test_bot.py               # Automates FallbackIntent, slot priorities, build & live chat test
└── README.md                 # Architecture overview, troubleshooting lessons & quick start
```

---

## 🚀 Quick Start & Cleanup

1. **Deploy the infrastructure:**
   ```bash
   terraform init
   terraform apply -auto-approve
   ```
2. **Configure alias/build & run the automated multi-turn conversation test:**
   ```bash
   pip install boto3
   python test_bot.py
   ```
3. **Destroy all AWS resources (Clean Up):**
   ```bash
   terraform destroy -auto-approve
   ```
