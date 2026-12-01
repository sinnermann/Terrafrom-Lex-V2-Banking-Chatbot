# Automatically zips lambda/banking_bot.py during "terraform apply".
data "archive_file" "banking_bot_zip" {
  type        = "zip"
  source_file = "${path.module}/lambda/banking_bot.py"
  output_path = "${path.module}/.terraform/banking_bot.zip"
}

# Creates the BankingBotEnglish Python 3.13 Lambda function for intent fulfillment.
resource "aws_lambda_function" "banking_bot" {
  function_name    = "BankingBotEnglish"
  role             = aws_iam_role.lambda_role.arn
  handler          = "banking_bot.lambda_handler"
  runtime          = "python3.13"
  timeout          = 15
  filename         = data.archive_file.banking_bot_zip.output_path
  source_code_hash = data.archive_file.banking_bot_zip.output_base64sha256
}

# Resource-based policy: Allows Amazon Lex V2 to invoke BankingBotEnglish during fulfillment.
resource "aws_lambda_permission" "allow_lex" {
  statement_id  = "AllowExecutionFromAmazonLexV2"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.banking_bot.function_name
  principal     = join(".", ["lexv2", "amazonaws", "com"])
}
