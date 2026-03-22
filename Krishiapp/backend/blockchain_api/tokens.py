from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from web3 import Web3
from .config import NETWORK_URLS
from .contracts import ERC20Token
from django.views.decorators.csrf import csrf_exempt
from django.utils.decorators import method_decorator

@method_decorator(csrf_exempt, name='dispatch')
class TokenDetailsView(APIView):
    def post(self, request):
        try:
            address = request.data.get('address')
            token_address = request.data.get('token_address')
            network = request.data.get('network', 'sepolia')
            
            if not address or not token_address:
                return Response(
                    {'error': 'Both wallet address and token address are required'},
                    status=status.HTTP_400_BAD_REQUEST
                )
            
            # Initialize Web3 with the selected network
            network_url = NETWORK_URLS.get(network)
            if not network_url:
                return Response({'error': 'Invalid network'}, status=status.HTTP_400_BAD_REQUEST)
            
            w3 = Web3(Web3.HTTPProvider(network_url))
            
            # Validate addresses
            if not w3.is_address(address) or not w3.is_address(token_address):
                return Response({'error': 'Invalid address'}, status=status.HTTP_400_BAD_REQUEST)
            
            # Get token details
            token = ERC20Token(token_address, w3)
            
            # Get token details with debug info
            name = token.get_name()
            symbol = token.get_symbol()
            decimals = token.get_decimals()
            balance = token.get_balance(address)
            
            print(f"Token Details Debug:")
            print(f"Name: {name}")
            print(f"Symbol: {symbol}")
            print(f"Decimals: {decimals}")
            print(f"Balance for {address}: {balance}")
            
            return Response({
                'name': name,
                'symbol': symbol,
                'decimals': decimals,
                'balance': balance,
                'token_address': token_address,
                'network': network,
            })
            
        except Exception as e:
            print(f"Error in TokenDetailsView: {str(e)}")
            return Response({'error': str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)

@method_decorator(csrf_exempt, name='dispatch')
class TokenTransferView(APIView):
    def post(self, request):
        try:
            from_address = request.data.get('from_address')
            to_address = request.data.get('to_address')
            token_address = request.data.get('token_address')
            amount = float(request.data.get('amount', 0))
            private_key = request.data.get('private_key')
            network = request.data.get('network', 'sepolia')
            
            if not all([from_address, to_address, token_address, amount, private_key]):
                return Response(
                    {'error': 'Missing required parameters'},
                    status=status.HTTP_400_BAD_REQUEST
                )
            
            # Initialize Web3 with the selected network
            network_url = NETWORK_URLS.get(network)
            if not network_url:
                return Response({'error': 'Invalid network'}, status=status.HTTP_400_BAD_REQUEST)
            
            w3 = Web3(Web3.HTTPProvider(network_url))
            
            # Validate addresses
            if not all(w3.is_address(addr) for addr in [from_address, to_address, token_address]):
                return Response({'error': 'Invalid address'}, status=status.HTTP_400_BAD_REQUEST)
            
            # Transfer tokens
            token = ERC20Token(token_address, w3)
            
            # Get balance before transfer
            balance_before = token.get_balance(from_address)
            print(f"Balance before transfer: {balance_before}")
            
            if balance_before < amount:
                return Response(
                    {'error': f'Insufficient balance. Available: {balance_before}, Requested: {amount}'},
                    status=status.HTTP_400_BAD_REQUEST
                )
            
            tx_hash = token.transfer(from_address, private_key, to_address, amount)
            
            # Get balance after transfer
            balance_after = token.get_balance(from_address)
            print(f"Balance after transfer: {balance_after}")
            
            return Response({
                'transaction_hash': tx_hash,
                'message': 'Transfer initiated successfully',
                'balance_before': balance_before,
                'balance_after': balance_after,
                'amount_sent': amount,
            })
            
        except ValueError as e:
            return Response({'error': str(e)}, status=status.HTTP_400_BAD_REQUEST)
        except Exception as e:
            print(f"Error in TokenTransferView: {str(e)}")
            return Response({'error': str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
