from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from web3 import Web3
from eth_account import Account
import json
from .config import NETWORK_URLS, DEFAULT_NETWORK
from django.views.decorators.csrf import csrf_exempt
from django.utils.decorators import method_decorator

@method_decorator(csrf_exempt, name='dispatch')
class WalletDetailsView(APIView):
    def post(self, request):
        try:
            address = request.data.get('address')
            private_key = request.data.get('private_key')
            network = request.data.get('network', DEFAULT_NETWORK)
            
            if not address:
                return Response({'error': 'Wallet address is required'}, status=status.HTTP_400_BAD_REQUEST)
            
            # Initialize Web3 with the selected network
            network_url = NETWORK_URLS.get(network)
            if not network_url:
                return Response({'error': 'Invalid network'}, status=status.HTTP_400_BAD_REQUEST)
            
            w3 = Web3(Web3.HTTPProvider(network_url))
            
            # Validate address
            if not w3.is_address(address):
                return Response({'error': 'Invalid Ethereum address'}, status=status.HTTP_400_BAD_REQUEST)
            
            # Create account instance if private key is provided
            account = None
            if private_key:
                try:
                    account = Account.from_key(private_key)
                    if account.address.lower() != address.lower():
                        return Response({'error': 'Private key does not match address'}, 
                                     status=status.HTTP_400_BAD_REQUEST)
                except Exception as e:
                    return Response({'error': 'Invalid private key'}, 
                                 status=status.HTTP_400_BAD_REQUEST)
            
            # Get wallet balance
            balance = w3.eth.get_balance(address)
            balance_eth = w3.from_wei(balance, 'ether')
            
            # Get transaction count
            nonce = w3.eth.get_transaction_count(address)
            
            # Get network chain ID
            chain_id = w3.eth.chain_id
            
            return Response({
                'address': address,
                'balance': str(balance_eth),
                'transaction_count': nonce,
                'chain_id': chain_id,
                'network': network,
                'has_private_key': account is not None
            })
            
        except Exception as e:
            return Response({'error': str(e)}, status=status.HTTP_500_INTERNAL_SERVER_ERROR)
