# AWS Region where Amazon Lex V2 and AWS Lambda will be deployed.
variable "aws_region" {
  description = "AWS region for Amazon Lex V2 and Lambda"
  type        = string
  default     = "us-east-1"
}

# Project prefix applied to IAM and Lambda resource names.
variable "project_name" {
  description = "Prefix for naming AWS resources"
  type        = string
  default     = "banker-bot-tf"
}

# Name of the Amazon Lex V2 chatbot.
variable "bot_name" {
  description = "Amazon Lex V2 bot name"
  type        = string
  default     = "FinalProjectBankerBot"
}

# Polly voice used by Amazon Lex V2 for voice interactions.
variable "voice_id" {
  description = "Voice ID for Amazon Lex V2 English (US) locale"
  type        = string
  default     = "Danielle"
}
