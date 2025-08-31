import json
import logging
from typing import Dict, Any

# Configure logging
logger = logging.getLogger()
logger.setLevel(logging.INFO)

def lambda_handler(event: Dict[str, Any], context: Any) -> Dict[str, Any]:
    """
    Lambda function handler that sums two query parameters
    
    Expected query parameters:
    - a: first number
    - b: second number
    
    Returns JSON response with sum and input parameters
    """
    try:
        # Get query parameters from the event
        query_params = event.get('queryStringParameters', {}) or {}
        
        # Extract the two numbers from query parameters
        a_str = query_params.get('a')
        b_str = query_params.get('b')
        
        # Validate that both parameters are provided
        if a_str is None or b_str is None:
            return {
                'statusCode': 400,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'error': 'Missing required query parameters: a and b',
                    'message': 'Please provide both parameters in the URL: ?a=<number>&b=<number>'
                })
            }
        
        # Convert to float to handle both integers and decimals
        try:
            a = float(a_str)
            b = float(b_str)
        except ValueError:
            return {
                'statusCode': 400,
                'headers': {
                    'Content-Type': 'application/json',
                    'Access-Control-Allow-Origin': '*'
                },
                'body': json.dumps({
                    'error': 'Invalid number format',
                    'message': 'Both parameters must be valid numbers'
                })
            }
        
        # Calculate the sum
        result = a + b
        
        # Log the operation
        logger.info(f"Sum operation: {a} + {b} = {result}")
        
        # Return success response
        return {
            'statusCode': 200,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'result': result,
                'operation': 'sum',
                'parameters': {
                    'a': a,
                    'b': b
                },
                'message': f'Successfully calculated sum of {a} and {b}'
            })
        }
        
    except Exception as e:
        # Log the error
        logger.error(f"Error in lambda_handler: {str(e)}")
        
        # Return error response
        return {
            'statusCode': 500,
            'headers': {
                'Content-Type': 'application/json',
                'Access-Control-Allow-Origin': '*'
            },
            'body': json.dumps({
                'error': 'Internal server error',
                'message': 'An unexpected error occurred'
            })
        }
