import pytest
import json
from app import lambda_handler

class TestLambdaHandler:
    """Test cases for the lambda_handler function"""
    
    def test_valid_sum_integers(self):
        """Test summing two valid integers"""
        event = {
            'queryStringParameters': {
                'a': '5',
                'b': '3'
            }
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['result'] == 8.0
        assert body['parameters']['a'] == 5.0
        assert body['parameters']['b'] == 3.0
        assert body['operation'] == 'sum'
    
    def test_valid_sum_decimals(self):
        """Test summing two valid decimal numbers"""
        event = {
            'queryStringParameters': {
                'a': '5.5',
                'b': '3.2'
            }
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['result'] == 8.7
        assert body['parameters']['a'] == 5.5
        assert body['parameters']['b'] == 3.2
    
    def test_missing_parameter_a(self):
        """Test missing parameter 'a'"""
        event = {
            'queryStringParameters': {
                'b': '3'
            }
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 400
        body = json.loads(response['body'])
        assert 'error' in body
        assert 'Missing required query parameters' in body['error']
    
    def test_missing_parameter_b(self):
        """Test missing parameter 'b'"""
        event = {
            'queryStringParameters': {
                'a': '5'
            }
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 400
        body = json.loads(response['body'])
        assert 'error' in body
        assert 'Missing required query parameters' in body['error']
    
    def test_missing_all_parameters(self):
        """Test missing all parameters"""
        event = {
            'queryStringParameters': {}
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 400
        body = json.loads(response['body'])
        assert 'error' in body
        assert 'Missing required query parameters' in body['error']
    
    def test_invalid_number_format(self):
        """Test invalid number format"""
        event = {
            'queryStringParameters': {
                'a': 'abc',
                'b': '3'
            }
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 400
        body = json.loads(response['body'])
        assert 'error' in body
        assert 'Invalid number format' in body['error']
    
    def test_no_query_string_parameters(self):
        """Test when queryStringParameters is None"""
        event = {}
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 400
        body = json.loads(response['body'])
        assert 'error' in body
        assert 'Missing required query parameters' in body['error']
    
    def test_negative_numbers(self):
        """Test summing negative numbers"""
        event = {
            'queryStringParameters': {
                'a': '-5',
                'b': '-3'
            }
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['result'] == -8.0
        assert body['parameters']['a'] == -5.0
        assert body['parameters']['b'] == -3.0
    
    def test_zero_values(self):
        """Test summing with zero values"""
        event = {
            'queryStringParameters': {
                'a': '0',
                'b': '0'
            }
        }
        
        response = lambda_handler(event, None)
        
        assert response['statusCode'] == 200
        body = json.loads(response['body'])
        assert body['result'] == 0.0
        assert body['parameters']['a'] == 0.0
        assert body['parameters']['b'] == 0.0

if __name__ == '__main__':
    pytest.main([__file__, '-v'])
