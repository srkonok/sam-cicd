.PHONY: help build test deploy clean local-api install-deps

# Default target
help:
	@echo "Available commands:"
	@echo "  make install-deps  - Install Python dependencies"
	@echo "  make test         - Run unit tests"
	@echo "  make build        - Build SAM application"
	@echo "  make local-api    - Start local API for testing"
	@echo "  make deploy       - Deploy to AWS (dev stage)"
	@echo "  make deploy-prod  - Deploy to AWS (prod stage)"
	@echo "  make clean        - Clean build artifacts"
	@echo "  make help         - Show this help message"

# Install Python dependencies
install-deps:
	@echo "Installing Python dependencies..."
	cd src && pip install pytest pytest-cov

# Run tests
test:
	@echo "Running tests..."
	cd src && python -m pytest -v --cov=app --cov-report=html

# Build SAM application
build:
	@echo "Building SAM application..."
	sam build --use-container

# Start local API
local-api: build
	@echo "Starting local API..."
	sam local start-api

# Deploy to dev environment
deploy: build
	@echo "Deploying to dev environment..."
	./deploy.sh dev

# Deploy to production environment
deploy-prod: build
	@echo "Deploying to production environment..."
	./deploy.sh prod

# Clean build artifacts
clean:
	@echo "Cleaning build artifacts..."
	rm -rf .aws-sam/
	rm -rf src/htmlcov/
	rm -rf src/.pytest_cache/
	find . -name "*.pyc" -delete
	find . -name "__pycache__" -delete

# Show stack status
status:
	@echo "Checking CloudFormation stack status..."
	aws cloudformation describe-stacks --stack-name sum-app-dev --query 'Stacks[0].StackStatus' --output text 2>/dev/null || echo "Stack not found"

# Show API URL
api-url:
	@echo "Getting API Gateway URL..."
	aws cloudformation describe-stacks --stack-name sum-app-dev --query 'Stacks[0].Outputs[?OutputKey==`SumApi`].OutputValue' --output text 2>/dev/null || echo "Stack not found or no output"

# Test deployed API
test-api: api-url
	@echo "Testing deployed API..."
	@API_URL=$$(aws cloudformation describe-stacks --stack-name sum-app-dev --query 'Stacks[0].Outputs[?OutputKey==`SumApi`].OutputValue' --output text 2>/dev/null); \
	if [ "$$API_URL" != "None" ] && [ "$$API_URL" != "" ]; then \
		echo "Testing: $$API_URL?a=5&b=3"; \
		curl -s "$$API_URL?a=5&b=3" | jq '.' 2>/dev/null || curl -s "$$API_URL?a=5&b=3"; \
	else \
		echo "API URL not found. Stack may not be deployed."; \
	fi

