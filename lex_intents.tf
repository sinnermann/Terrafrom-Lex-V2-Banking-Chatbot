locals {
  prompt_attempts = ["Initial", "Retry1", "Retry2"]
}

resource "aws_lexv2models_intent" "welcome" {
  bot_id      = aws_lexv2models_bot.banker_bot.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.en_us.locale_id
  name        = "WelcomeIntent"
  description = "Welcoming a user when they say hello."

  sample_utterance { utterance = "Hi" }
  sample_utterance { utterance = "Hello" }
  sample_utterance { utterance = "I need help" }
  sample_utterance { utterance = "Can you help me?" }

  closing_setting {
    active = true
    closing_response {
      message_group {
        message {
          plain_text_message {
            value = "Hi! I'm BB, the Banking Bot. How can I help you today?"
          }
        }
      }
    }
  }
}

resource "aws_lexv2models_intent" "check_balance" {
  bot_id      = aws_lexv2models_bot.banker_bot.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.en_us.locale_id
  name        = "CheckBalance"
  description = "Intent to check the balance in the specified account type."

  sample_utterance { utterance = "What's the balance in my account?" }
  sample_utterance { utterance = "Check my account balance" }
  sample_utterance { utterance = "I want to check the balance" }
  sample_utterance { utterance = "Can you help me with account balance?" }

  output_context {
    name                    = "contextCheckBalance"
    time_to_live_in_seconds = 90
    turns_to_live           = 5
  }

  fulfillment_code_hook {
    enabled = true
  }
}

resource "aws_lexv2models_intent" "followup_check_balance" {
  bot_id      = aws_lexv2models_bot.banker_bot.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.en_us.locale_id
  name        = "FollowupCheckBalance"
  description = "Intent to allow a follow-up balance check request without authentication."
  depends_on  = [aws_lexv2models_intent.check_balance]

  sample_utterance { utterance = "How about my other account?" }

  sample_utterance { utterance = "How about my other account?" }


  input_context {
    name = "contextCheckBalance"
  }

  fulfillment_code_hook {
    enabled = true
  }
}

resource "aws_lexv2models_intent" "transfer_funds" {
  bot_id      = aws_lexv2models_bot.banker_bot.id
  bot_version = "DRAFT"
  locale_id   = aws_lexv2models_bot_locale.en_us.locale_id
  name        = "TransferFunds"
  description = "Help user transfer funds between bank accounts"

  sample_utterance { utterance = "Can I make a transfer?" }
  sample_utterance { utterance = "I want to transfer funds" }
  sample_utterance { utterance = "Would you be able to help me with a transfer?" }
  sample_utterance { utterance = "Need to make a transfer" }

  confirmation_setting {
    active = true
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "Got it. So we are transferring {transferAmount} from {sourceAccountType} to {targetAccountType}. Can I go ahead with the transfer?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
    declination_response {
      message_group {
        message {
          plain_text_message {
            value = "The transfer has been cancelled."
          }
        }
      }
    }
  }

  fulfillment_code_hook {
    enabled = true
  }
}

resource "aws_lexv2models_slot" "cb_account_type" {
  bot_id       = aws_lexv2models_bot.banker_bot.id
  bot_version  = "DRAFT"
  locale_id    = aws_lexv2models_bot_locale.en_us.locale_id
  intent_id    = aws_lexv2models_intent.check_balance.intent_id
  name         = "accountType"
  slot_type_id = aws_lexv2models_slot_type.account_type.slot_type_id

  value_elicitation_setting {
    slot_constraint = "Required"
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "For which account would you like your balance?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
  }
}

resource "aws_lexv2models_slot" "cb_dob" {
  bot_id       = aws_lexv2models_bot.banker_bot.id
  bot_version  = "DRAFT"
  locale_id    = aws_lexv2models_bot_locale.en_us.locale_id
  intent_id    = aws_lexv2models_intent.check_balance.intent_id
  name         = "dateOfBirth"
  slot_type_id = "AMAZON.Date"

  value_elicitation_setting {
    slot_constraint = "Required"
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "For verification purposes, what is your date of birth?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
  }
}

resource "aws_lexv2models_slot" "fcb_account_type" {
  bot_id       = aws_lexv2models_bot.banker_bot.id
  bot_version  = "DRAFT"
  locale_id    = aws_lexv2models_bot_locale.en_us.locale_id
  intent_id    = aws_lexv2models_intent.followup_check_balance.intent_id
  name         = "accountType"
  slot_type_id = aws_lexv2models_slot_type.account_type.slot_type_id

  value_elicitation_setting {
    slot_constraint = "Required"
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "For which account would you like your balance?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
  }
}

resource "aws_lexv2models_slot" "fcb_dob" {
  bot_id       = aws_lexv2models_bot.banker_bot.id
  bot_version  = "DRAFT"
  locale_id    = aws_lexv2models_bot_locale.en_us.locale_id
  intent_id    = aws_lexv2models_intent.followup_check_balance.intent_id
  name         = "dateOfBirth"
  slot_type_id = "AMAZON.Date"

  value_elicitation_setting {
    slot_constraint = "Required"
    default_value_specification {
      default_value_list {
        default_value = "#contextCheckBalance.dateOfBirth"
      }
    }
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "For verification purposes, what is your date of birth?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
  }
}

resource "aws_lexv2models_slot" "tf_source_account" {
  bot_id       = aws_lexv2models_bot.banker_bot.id
  bot_version  = "DRAFT"
  locale_id    = aws_lexv2models_bot_locale.en_us.locale_id
  intent_id    = aws_lexv2models_intent.transfer_funds.intent_id
  name         = "sourceAccountType"
  slot_type_id = aws_lexv2models_slot_type.account_type.slot_type_id

  value_elicitation_setting {
    slot_constraint = "Required"
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "Which account would you like to transfer from?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
  }
}

resource "aws_lexv2models_slot" "tf_target_account" {
  bot_id       = aws_lexv2models_bot.banker_bot.id
  bot_version  = "DRAFT"
  locale_id    = aws_lexv2models_bot_locale.en_us.locale_id
  intent_id    = aws_lexv2models_intent.transfer_funds.intent_id
  name         = "targetAccountType"
  slot_type_id = aws_lexv2models_slot_type.account_type.slot_type_id

  value_elicitation_setting {
    slot_constraint = "Required"
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "Which account are you transferring to?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
  }
}

resource "aws_lexv2models_slot" "tf_amount" {
  bot_id       = aws_lexv2models_bot.banker_bot.id
  bot_version  = "DRAFT"
  locale_id    = aws_lexv2models_bot_locale.en_us.locale_id
  intent_id    = aws_lexv2models_intent.transfer_funds.intent_id
  name         = "transferAmount"
  slot_type_id = "AMAZON.Number"

  value_elicitation_setting {
    slot_constraint = "Required"
    prompt_specification {
      allow_interrupt            = true
      max_retries                = 2
      message_selection_strategy = "Random"
      message_group {
        message {
          plain_text_message {
            value = "How much money would you like to transfer?"
          }
        }
      }
      dynamic "prompt_attempts_specification" {
        for_each = local.prompt_attempts
        content {
          map_block_key   = prompt_attempts_specification.value
          allow_interrupt = true
          allowed_input_types {
            allow_audio_input = true
            allow_dtmf_input  = true
          }
          audio_and_dtmf_input_specification {
            start_timeout_ms = 4000
            audio_specification {
              end_timeout_ms = 640
              max_length_ms  = 15000
            }
            dtmf_specification {
              deletion_character = "*"
              end_character      = "#"
              end_timeout_ms     = 5000
              max_length         = 513
            }
          }
          text_input_specification {
            start_timeout_ms = 30000
          }
        }
      }
    }
  }
}
