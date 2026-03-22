import os
import pickle
from .blockchain import Blockchain
from .blockchain_data_provider import BlockchainDataProvider
from .crop_recommender import CropRecommender

class BlockchainManager:
    _instance = None
    _blockchain = None
    _data_provider = None
    _recommender = None
    
    def __new__(cls):
        if cls._instance is None:
            cls._instance = super(BlockchainManager, cls).__new__(cls)
            cls._instance._load_or_create_blockchain()
        return cls._instance
    
    def _load_or_create_blockchain(self):
        blockchain_file = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'data', 'blockchain.pickle')
        
        if os.path.exists(blockchain_file):
            try:
                with open(blockchain_file, 'rb') as f:
                    self._blockchain = pickle.load(f)
                print("Blockchain loaded from file")
            except Exception as e:
                print(f"Error loading blockchain: {e}")
                self._blockchain = Blockchain(difficulty=4)
        else:
            self._blockchain = Blockchain(difficulty=4)
            print("New blockchain created")
        
        self._data_provider = BlockchainDataProvider(self._blockchain)
        self._recommender = CropRecommender(self._data_provider)
    
    def save_blockchain(self):
        blockchain_file = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'data', 'blockchain.pickle')
        os.makedirs(os.path.dirname(blockchain_file), exist_ok=True)
        
        try:
            with open(blockchain_file, 'wb') as f:
                pickle.dump(self._blockchain, f)
            print("Blockchain saved to file")
            return True
        except Exception as e:
            print(f"Error saving blockchain: {e}")
            return False
    
    def is_initialized(self):
        return len(self._blockchain.chain) > 1  # More than just genesis block
    
    def initialize_from_csv(self, csv_path):
        if not self.is_initialized():
            self._blockchain.load_csv_data(csv_path)
            self._data_provider.refresh()
            self.save_blockchain()
            return True
        return False
    
    def get_blockchain(self):
        return self._blockchain
    
    def get_data_provider(self):
        return self._data_provider
    
    def get_recommender(self):
        return self._recommender

