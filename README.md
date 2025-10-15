# Hello Jean Terraform World - TypeScript Lambda

This project creates a TypeScript Lambda function deployed to AWS using Terraform. The Lambda returns a JSON response with a "Hello Jean Terraform World!" message.

## Project Structure

```
├── main.tf                           # Terraform configuration
├── lambda/
│   ├── src/
│   │   └── index.ts                 # TypeScript Lambda source code
│   ├── dist/
│   │   └── index.js                 # Compiled JavaScript
│   ├── package.json                 # Node.js dependencies
│   ├── tsconfig.json               # TypeScript configuration
│   └── lambda-deployment.zip       # Lambda deployment package
```

## Prerequisites

1. **AWS CLI configured**: Run `aws configure` or set up AWS SSO
2. **Node.js and npm**: For building the TypeScript Lambda
3. **Terraform**: For infrastructure deployment

## Setup AWS Credentials

Choose one of the following methods:

### Option 1: AWS Configure (Simple)
```bash
aws configure
```
Enter your AWS Access Key ID, Secret Access Key, region (e.g., us-east-1), and output format (json).

### Option 2: AWS SSO (Recommended for Organizations)
```bash
aws configure sso
```
Follow the prompts to set up SSO authentication.

### Option 3: Environment Variables
```bash
export AWS_ACCESS_KEY_ID="your-access-key-id"
export AWS_SECRET_ACCESS_KEY="your-secret-access-key"
export AWS_DEFAULT_REGION="us-east-1"
```

## Deployment Steps

1. **Initialize Terraform**:
   ```bash
   terraform init
   ```

2. **Plan the deployment**:
   ```bash
   terraform plan
   ```

3. **Apply the configuration**:
   ```bash
   terraform apply
   ```
   Type `yes` when prompted.

4. **Get the API endpoint**:
   After deployment, Terraform will output the API Gateway endpoint URL.

## Testing the Lambda

Once deployed, you can test the Lambda function by:

1. **Using the API Gateway endpoint**:
   ```bash
   curl https://your-api-id.execute-api.us-east-1.amazonaws.com/prod/hello
   ```

2. **Using AWS CLI**:
   ```bash
   aws lambda invoke --function-name hello-jean-terraform --payload '{}' response.json
   cat response.json
   ```

## Expected Response

The Lambda function returns a JSON response like:

```json
{
  "message": "Hello Jean Terraform World!",
  "timestamp": "2025-10-08T17:52:00.000Z",
  "requestId": "12345678-1234-1234-1234-123456789012",
  "functionName": "hello-jean-terraform",
  "version": "$LATEST"
}
```

## Clean Up

To destroy the infrastructure and avoid charges:

```bash
terraform destroy
```

## Modifying the Lambda

1. Edit `lambda/src/index.ts`
2. Rebuild the package:
   ```bash
   cd lambda
   npm run package
   ```
3. Re-deploy:
   ```bash
   terraform apply
   ```

## Architecture

- **AWS Lambda**: Runs the TypeScript/Node.js function
- **API Gateway**: Provides HTTP endpoint to invoke the Lambda
- **IAM Role**: Gives Lambda permission to write CloudWatch logs
- **CloudWatch Logs**: Stores Lambda execution logs