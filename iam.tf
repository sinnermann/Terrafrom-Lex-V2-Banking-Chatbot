# ==============================================================================
# 1. IAM ROLE FOR AWS LAMBDA (BankingBotEnglish)
# ==============================================================================
data "aws_iam_policy_document" "lambda_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = [join(".", ["lambda", "amazonaws", "com"])]
    }
  }
}

resource "aws_iam_role" "lambda_role" {
  name               = "${var.project_name}-lambda-role"
  assume_role_policy = data.aws_iam_policy_document.lambda_assume.json
}

# Grants basic CloudWatch Logs write permissions to the Lambda function.
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# ==============================================================================
# 2. IAM SERVICE ROLE FOR AMAZON LEX V2 (FinalProjectBankerBot)
# ==============================================================================
data "aws_iam_policy_document" "lex_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = [join(".", ["lexv2", "amazonaws", "com"])]
    }
  }
}

resource "aws_iam_role" "lex_role" {
  name               = "${var.project_name}-lex-role"
  assume_role_policy = data.aws_iam_policy_document.lex_assume.json
}

# Grants Amazon Lex permission to synthesize speech with Polly and write CloudWatch logs.
data "aws_iam_policy_document" "lex_permissions" {
  statement {
    effect    = "Allow"
    actions   = ["polly:SynthesizeSpeech"]
    resources = ["*"]
  }
}

resource "aws_iam_role_policy" "lex_policy" {
  name   = "${var.project_name}-lex-policy"
  role   = aws_iam_role.lex_role.id
  policy = data.aws_iam_policy_document.lex_permissions.json
}
