from rest_framework.views import APIView
from rest_framework.response import Response
from rest_framework import status
from .blockchain_manager import BlockchainManager

class BlockchainInfoView(APIView):
    def get(self, request):
        manager = BlockchainManager()
        blockchain = manager.get_blockchain()
        
        chain_info = {
            'chain_length': len(blockchain.chain),
            'is_valid': blockchain.is_chain_valid(),
            'latest_block_hash': blockchain.get_latest_block().hash,
        }
        
        return Response(chain_info)

class BlockDataView(APIView):
    def get(self, request, block_index):
        manager = BlockchainManager()
        blockchain = manager.get_blockchain()
        
        block_data = blockchain.get_block_data(int(block_index))
        return Response(block_data)

class TransactionHistoryView(APIView):
    def get(self, request, block_index, transaction_index):
        manager = BlockchainManager()
        blockchain = manager.get_blockchain()
        
        history = blockchain.get_transaction_history(int(block_index), int(transaction_index))
        return Response(history)

class SearchTransactionsView(APIView):
    def post(self, request):
        manager = BlockchainManager()
        blockchain = manager.get_blockchain()
        
        criteria = request.data
        results = blockchain.search_transactions(criteria)
        return Response(results)

class RecommendCropView(APIView):
    def get(self, request, district):
        manager = BlockchainManager()
        recommender = manager.get_recommender()
        
        recommendation = recommender.recommend_crop(district)
        return Response(recommendation)

class UpdateTransactionView(APIView):
    def post(self, request, block_index, transaction_index):
        manager = BlockchainManager()
        blockchain = manager.get_blockchain()
        
        new_data = request.data
        success = blockchain.update_transaction(int(block_index), int(transaction_index), new_data)
        
        if success:
            manager.save_blockchain()
            return Response({'status': 'success'})
        else:
            return Response({'status': 'error', 'message': 'Failed to update transaction'}, 
                           status=status.HTTP_400_BAD_REQUEST)

