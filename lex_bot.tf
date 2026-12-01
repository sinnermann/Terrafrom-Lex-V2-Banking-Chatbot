# 1. AMAZON LEX V2 BOT: Top-level bot container with COPPA disabled and 5-minute idle timeout.
resource "aws_lexv2models_bot" "banker_bot" {
  name                        = var.bot_name
  description                 = "Banker Bot to help customer check their balance and make transfers."
  role_arn                    = aws_iam_role.lex_role.arn
  idle_session_ttl_in_seconds = 300

  data_privacy {
    child_directed = false
  }
}

# 2. BOT LOCALE: Configures English (US), Danielle voice, and 0.40 NLU confidence threshold.
resource "aws_lexv2models_bot_locale" "en_us" {
  bot_id                           = aws_lexv2models_bot.banker_bot.id
  bot_version                      = "DRAFT"
  locale_id                        = "en_US"
  n_lu_intent_confidence_threshold = 0.40

  voice_settings {
    voice_id = var.voice_id
    engine   = "neural"
  }

}

# 3. CUSTOM SLOT TYPE (accountType): Restricted to Checking, Savings, and Credits + card synonyms.
resource "aws_lexv2models_slot_type" "account_type" {
  bot_id      = aws_lexv2models_bot.banker_bot.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.en_us.locale_id
  name        = "accountType"
  description = "Supported bank account types (Checking, Savings, Credits)"

  value_selection_setting {
    resolution_strategy = "TopResolution"
  }


  slot_type_values {
    sample_value {
      value = "Checking"
    }
  }

  slot_type_values {
    sample_value {
      value = "Savings"
    }
  }

  slot_type_values {
    sample_value {
      value = "Credits"
    }
    synonyms {
      value = "credit card"
    }
    synonyms {
      value = "visa"
    }
    synonyms {
      value = "mastercard"
    }
    synonyms {
      value = "amex"
    }
    synonyms {
      value = "american express"
    }
  }
}
