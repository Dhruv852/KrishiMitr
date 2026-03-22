import hashlib
import json
from datetime import datetime
import csv
from typing import List, Dict, Any

class Transaction:
    def __init__(self, data: Dict[str, Any], timestamp: str = None):
        self.data = data
        self.timestamp = timestamp or datetime.now().isoformat()
    
    def to_dict(self) -> Dict:
        return {
            'data': self.data,
            'timestamp': self.timestamp
        }

class Block:
    def __init__(self, index: int, transactions: List[Transaction], previous_hash: str):
        self.index = index
        self.timestamp = datetime.now().isoformat()
        self.transactions = transactions
        self.previous_hash = previous_hash
        self.nonce = 0
        self.hash = self.calculate_hash()
    
    def calculate_hash(self) -> str:
        block_string = json.dumps({
            'index': self.index,
            'timestamp': self.timestamp,
            'transactions': [t.to_dict() for t in self.transactions],
            'previous_hash': self.previous_hash,
            'nonce': self.nonce
        }, sort_keys=True)
        return hashlib.sha256(block_string.encode()).hexdigest()
    
    def mine_block(self, difficulty: int):
        while self.hash[:difficulty] != '0' * difficulty:
            self.nonce += 1
            self.hash = self.calculate_hash()

class Blockchain:
    def __init__(self, difficulty: int = 4):
        self.chain: List[Block] = []
        self.difficulty = difficulty
        self.pending_transactions: List[Transaction] = []
        self.create_genesis_block()
    
    def create_genesis_block(self):
        genesis_block = Block(0, [], '0')
        genesis_block.mine_block(self.difficulty)
        self.chain.append(genesis_block)
    
    def get_latest_block(self) -> Block:
        return self.chain[-1]
    
    def add_transaction(self, transaction: Transaction):
        self.pending_transactions.append(transaction)
    
    def mine_pending_transactions(self):
        if not self.pending_transactions:
            return False
        
        new_block = Block(
            len(self.chain),
            self.pending_transactions,
            self.get_latest_block().hash
        )
        
        new_block.mine_block(self.difficulty)
        self.chain.append(new_block)
        self.pending_transactions = []
        return True
    
    def is_chain_valid(self) -> bool:
        for i in range(1, len(self.chain)):
            current_block = self.chain[i]
            previous_block = self.chain[i-1]
            
            if current_block.hash != current_block.calculate_hash():
                return False
            
            if current_block.previous_hash != previous_block.hash:
                return False
        
        return True
    
    def load_csv_data(self, file_path: str):
        with open(file_path, 'r') as file:
            csv_reader = csv.DictReader(file)
            for row in csv_reader:
                transaction = Transaction(dict(row))
                self.add_transaction(transaction)
                # Mine after every 10 transactions to keep blocks reasonably sized
                if len(self.pending_transactions) >= 10:
                    self.mine_pending_transactions()
            
            # Mine any remaining transactions
            if self.pending_transactions:
                self.mine_pending_transactions()
    
    def update_transaction(self, block_index: int, transaction_index: int, new_data: Dict[str, Any]) -> bool:
        if block_index >= len(self.chain):
            return False
        
        block = self.chain[block_index]
        if transaction_index >= len(block.transactions):
            return False
        
        # Create a new transaction with updated data while preserving timestamp
        old_transaction = block.transactions[transaction_index]
        new_transaction = Transaction(new_data, old_transaction.timestamp)
        
        # Add the update as a new transaction to maintain history
        update_record = Transaction({
            'type': 'UPDATE',
            'block_index': block_index,
            'transaction_index': transaction_index,
            'old_data': old_transaction.data,
            'new_data': new_data
        })
        
        self.add_transaction(update_record)
        self.mine_pending_transactions()
        return True

    def verify_transaction(self, block_index: int, transaction_index: int) -> bool:
        if block_index >= len(self.chain):
            return False
        
        block = self.chain[block_index]
        if transaction_index >= len(block.transactions):
            return False
        
        # Verify block hash
        if block.hash != block.calculate_hash():
            return False
        
        # Verify chain continuity
        if block_index > 0:
            previous_block = self.chain[block_index - 1]
            if block.previous_hash != previous_block.hash:
                return False
        
        return True

    def get_block_data(self, block_index: int) -> Dict:
        if block_index >= len(self.chain):
            return {'error': 'Block index out of range'}
        
        block = self.chain[block_index]
        return {
            'index': block.index,
            'timestamp': block.timestamp,
            'transactions': [t.data for t in block.transactions],
            'hash': block.hash,
            'previous_hash': block.previous_hash
        }
    
    def get_transaction_history(self, block_index: int, transaction_index: int) -> List[Dict]:
        history = []
        # Get original transaction
        if block_index < len(self.chain):
            block = self.chain[block_index]
            if transaction_index < len(block.transactions):
                original = block.transactions[transaction_index]
                history.append({
                    'timestamp': original.timestamp,
                    'data': original.data,
                    'type': 'ORIGINAL'
                })
        
        # Find updates in subsequent blocks
        for block in self.chain[block_index + 1:]:
            for transaction in block.transactions:
                if isinstance(transaction.data, dict) and transaction.data.get('type') == 'UPDATE':
                    if (transaction.data.get('block_index') == block_index and
                        transaction.data.get('transaction_index') == transaction_index):
                        history.append({
                            'timestamp': transaction.timestamp,
                            'old_data': transaction.data['old_data'],
                            'new_data': transaction.data['new_data'],
                            'type': 'UPDATE'
                        })
        
        return history
    
    def search_transactions(self, criteria: Dict[str, Any]) -> List[Dict]:
        results = []
        for block_index, block in enumerate(self.chain):
            for tx_index, transaction in enumerate(block.transactions):
                # Skip update records in search
                if isinstance(transaction.data, dict) and transaction.data.get('type') == 'UPDATE':
                    continue
                
                # Check if transaction matches all criteria
                matches = True
                for key, value in criteria.items():
                    if key not in transaction.data or str(transaction.data[key]) != str(value):
                        matches = False
                        break
                
                if matches:
                    results.append({
                        'block_index': block_index,
                        'transaction_index': tx_index,
                        'timestamp': transaction.timestamp,
                        'data': transaction.data
                    })
        
        return results

