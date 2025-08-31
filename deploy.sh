#!/bin/bash

# SAM Application Deployment Script
# This script helps with building, testing, and deploying the SAM application

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
STACK_NAME="sum-app"
STAGE=${1:-dev}
REGION=${2:-us-east-1}

echo -e "${BLUE}🚀 SAM Application Deployment Script${NC}"
echo -e "${BLUE}=====================================${NC}"
echo -e "Stack Name: ${YELLOW}${STACK_NAME}-${STAGE}${NC}"
echo -e "Stage: ${YELLOW}${STAGE}${NC}"
echo -e "Region: ${YELLOW}${REGION}${NC}"
echo ""

# Function to print colored output
print_status() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Check if SAM CLI is installed
if ! command -v sam &> /dev/null; then
    print_error "SAM CLI is not installed. Please install it first."
    echo "Installation guide: https://docs.aws.amazon.com/serverless-application-model/latest/developerguide/install-sam-cli.html"
    exit 1
fi

# Check if AWS CLI is configured
if ! aws sts get-caller-identity &> /dev/null; then
    print_error "AWS CLI is not configured. Please run 'aws configure' first."
    exit 1
fi

print_status "Prerequisites check passed"

# Clean previous build
if [ -d ".aws-sam" ]; then
    print_status "Cleaning previous build artifacts"
    rm -rf .aws-sam
fi

# Build the application
print_status "Building SAM application..."
sam build --use-container

if [ $? -eq 0 ]; then
    print_status "Build completed successfully"
else
    print_error "Build failed"
    exit 1
fi

# Run tests
print_status "Running tests..."
cd src
python -m pytest -v
cd ..

if [ $? -eq 0 ]; then
    print_status "Tests passed"
else
    print_warning "Tests failed, but continuing with deployment"
fi

# Deploy the application
print_status "Deploying to AWS..."
sam deploy \
    --stack-name "${STACK_NAME}-${STAGE}" \
    --parameter-overrides Stage="${STAGE}" \
    --capabilities CAPABILITY_IAM \
    --region "${REGION}" \
    --no-confirm-changeset \
    --no-fail-on-empty-changeset

if [ $? -eq 0 ]; then
    print_status "Deployment completed successfully!"
    
    # Get the API Gateway URL
    print_status "Getting API Gateway URL..."
    API_URL=$(aws cloudformation describe-stacks \
        --stack-name "${STACK_NAME}-${STAGE}" \
        --query 'Stacks[0].Outputs[?OutputKey==`SumApi`].OutputValue' \
        --output text \
        --region "${REGION}")
    
    echo ""
    echo -e "${GREEN}🎉 Deployment Summary:${NC}"
    echo -e "Stack Name: ${YELLOW}${STACK_NAME}-${STAGE}${NC}"
    echo -e "API Gateway URL: ${YELLOW}${API_URL}${NC}"
    echo ""
    echo -e "${GREEN}🧪 Test your API:${NC}"
    echo -e "curl \"${API_URL}?a=5&b=3\""
    echo ""
    
    # Test the API
    print_status "Testing the deployed API..."
    if command -v jq &> /dev/null; then
        curl -s "${API_URL}?a=5&b=3" | jq '.'
    else
        curl -s "${API_URL}?a=5&b=3"
    fi
    
else
    print_error "Deployment failed"
    exit 1
fi

echo ""
print_status "Deployment script completed!"

