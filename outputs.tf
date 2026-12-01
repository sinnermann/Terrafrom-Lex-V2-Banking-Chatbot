# Outputs the created Lex V2 Bot ID and BankingBotEnglish Lambda ARN.
output "lex_bot_id" {
  description = "Amazon Lex V2 Bot ID"
  value       = aws_lexv2models_bot.banker_bot.id
}

output "lambda_function_arn" {
  description = "ARN of the BankingBotEnglish fulfillment Lambda function"
  value       = aws_lambda_function.banking_bot.arn
}
