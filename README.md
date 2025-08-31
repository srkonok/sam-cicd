# SAM Sum Application

A serverless application built with AWS SAM that provides an API endpoint to sum two numbers. The application takes two query parameters and returns their sum in JSON format.

## Features

- **RESTful API**: GET endpoint at `/sum` that accepts two query parameters
- **Input Validation**: Validates that both parameters are provided and are valid numbers
- **JSON Response**: Returns structured JSON responses with results and metadata
- **Error Handling**: Comprehensive error handling with appropriate HTTP status codes
- **CORS Support**: Configured for cross-origin requests
- **CI/CD Pipeline**: Automated deployment using GitHub Actions

## Architecture

- **AWS Lambda**: Python 3.9 runtime function
- **API Gateway**: REST API with automatic deployment
- **CloudFormation**: Infrastructure as code using SAM templates
- **GitHub Actions**: Automated testing, building, and deployment

## Prerequisites

- AWS CLI configured with appropriate credentials
- AWS SAM CLI installed
- Python 3.9+
- Docker (for local testing)

## Local Development

### 1. Clone the repository

```bash
git clone <your-repo-url>
cd Serverless
```

### 2. Install dependencies

```bash
# Install AWS SAM CLI
brew install aws-sam-cli  # macOS
# or
pip install aws-sam-cli

# Install Python dependencies
cd src
pip install pytest pytest-cov
```

### 3. Run tests locally

```bash
cd src
python -m pytest -v
```

### 4. Build and test locally

```bash
# Build the application
sam build

# Start local API
sam local start-api

# Test the endpoint
curl "http://localhost:3000/sum?a=5&b=3"
```

## API Usage

### Endpoint

```
GET /sum?a=<number>&b=<number>
```

### Parameters

- `a` (required): First number to sum
- `b` (required): Second number to sum

### Example Requests

```bash
# Sum two positive integers
curl "https://your-api-gateway-url/sum?a=5&b=3"

# Sum decimal numbers
curl "https://your-api-gateway-url/sum?a=5.5&b=3.2"

# Sum negative numbers
curl "https://your-api-gateway-url/sum?a=-5&b=-3"
```

### Response Format

#### Success Response (200)
```json
{
  "result": 8.0,
  "operation": "sum",
  "parameters": {
    "a": 5.0,
    "b": 3.0
  },
  "message": "Successfully calculated sum of 5.0 and 3.0"
}
```

#### Error Response (400)
```json
{
  "error": "Missing required query parameters: a and b",
  "message": "Please provide both parameters in the URL: ?a=<number>&b=<number>"
}
```

## Deployment

### GitHub Actions Setup

1. **Configure AWS Secrets** in your GitHub repository:
   - Go to Settings → Secrets and variables → Actions
   - Add the following secrets:
     - `AWS_ACCESS_KEY_ID`: Your AWS access key
     - `AWS_SECRET_ACCESS_KEY`: Your AWS secret key

2. **Configure Environments** (optional but recommended):
   - Create environments: `development`, `staging`, `production`
   - Add environment protection rules as needed

### Deployment Stages

- **Development**: Automatically deploys on push to `develop` branch
- **Staging**: Automatically deploys on push to `main` branch
- **Production**: Manual deployment via workflow dispatch

### Manual Deployment

```bash
# Build the application
sam build

# Deploy to AWS
sam deploy --guided
```

## Infrastructure

The SAM template creates:

- **Lambda Function**: `SumFunction` - handles the sum calculation
- **API Gateway**: `SumApi` - provides the REST endpoint
- **IAM Role**: Automatic role creation with necessary permissions
- **CloudWatch Logs**: Automatic logging for the Lambda function

## Testing

### Unit Tests

```bash
cd src
python -m pytest -v --cov=app --cov-report=html
```

### Integration Tests

```bash
# Deploy to dev environment
sam deploy --stack-name sum-app-dev --parameter-overrides Stage=dev

# Test the deployed endpoint
curl "$(aws cloudformation describe-stacks --stack-name sum-app-dev --query 'Stacks[0].Outputs[?OutputKey==`SumApi`].OutputValue' --output text)?a=10&b=20"
```

## Monitoring and Logging

- **CloudWatch Logs**: All Lambda function logs are automatically captured
- **API Gateway**: Request/response logging and metrics
- **CloudFormation**: Stack events and resource status

## Security

- **IAM**: Least privilege access for Lambda function
- **API Gateway**: CORS configured for web applications
- **Secrets**: AWS credentials stored securely in GitHub Secrets

## Troubleshooting

### Common Issues

1. **Permission Denied**: Ensure your AWS credentials have the necessary permissions
2. **Build Failures**: Check that Docker is running for containerized builds
3. **Deployment Errors**: Verify CloudFormation stack status in AWS Console

### Debug Commands

```bash
# Check SAM build status
sam build --debug

# View CloudFormation events
aws cloudformation describe-stack-events --stack-name sum-app-dev

# Test Lambda function locally
sam local invoke SumFunction --event events/test-event.json
```

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Add tests for new functionality
5. Submit a pull request

## License

This project is licensed under the MIT License.

## Support

For issues and questions:
1. Check the troubleshooting section
2. Review CloudWatch logs
3. Open an issue in the GitHub repository

