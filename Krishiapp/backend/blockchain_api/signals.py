from django.db.models.signals import post_migrate
from django.dispatch import receiver
import os
from .blockchain_manager import BlockchainManager

@receiver(post_migrate)
def initialize_blockchain(sender, **kwargs):
    """Initialize the blockchain after migrations"""
    if sender.name == 'blockchain_api':
        # Get the blockchain manager instance
        blockchain_manager = BlockchainManager()
        
        # Check if blockchain is already initialized
        if not blockchain_manager.is_initialized():
            # Get the path to the CSV file
            csv_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'data', 'ptato_rice_wheat.csv')
            
            # Initialize the blockchain with data from the CSV file
            if os.path.exists(csv_path):
                blockchain_manager.initialize_from_csv(csv_path)
                print("Blockchain initialized with data from CSV file")
            else:
                print(f"CSV file not found at {csv_path}")

