from typing import Dict, Any, List
import pandas as pd
import os
from .blockchain import Blockchain, Block, Transaction

class BlockchainDataProvider:
    def __init__(self, blockchain: Blockchain):
        self.blockchain = blockchain
        self.df = self._load_initial_data()
    
    def _load_initial_data(self) -> pd.DataFrame:
        # Try to load from CSV first
        csv_path = os.path.join(os.path.dirname(os.path.dirname(__file__)), 'data', 'agricultural_data.csv')
        if os.path.exists(csv_path):
            df = pd.read_csv(csv_path)
            # Add data to blockchain if not already present
            if not self._data_in_blockchain():
                self._add_data_to_blockchain(df)
            return df
        return self._load_data_from_blockchain()
    
    def _data_in_blockchain(self) -> bool:
        for block in self.blockchain.chain:
            for transaction in block.transactions:
                if isinstance(transaction.data, dict) and transaction.data.get('type') != 'UPDATE':
                    return True
        return False
    
    def _add_data_to_blockchain(self, df: pd.DataFrame):
        transactions = []
        for _, row in df.iterrows():
            data = row.to_dict()
            transactions.append(Transaction(data))
        new_block = Block(len(self.blockchain.chain), transactions, self.blockchain.chain[-1].hash if self.blockchain.chain else "0")
        new_block.mine_block(self.blockchain.difficulty)
        self.blockchain.chain.append(new_block)
        self.blockchain.pending_transactions = []
    
    def _load_data_from_blockchain(self) -> pd.DataFrame:
        # Collect all transactions from blockchain
        all_data = []
        for block in self.blockchain.chain:
            for transaction in block.transactions:
                # Skip update records
                if isinstance(transaction.data, dict) and transaction.data.get('type') != 'UPDATE':
                    all_data.append(transaction.data)
        
        # Convert to DataFrame
        df = pd.DataFrame(all_data) if all_data else pd.DataFrame()
        
        # Convert numeric columns to float
        numeric_columns = [
            'RICE AREA (1000 ha)', 'RICE PRODUCTION (1000 tons)', 'RICE YIELD (Kg per ha)',
            'WHEAT AREA (1000 ha)', 'WHEAT PRODUCTION (1000 tons)', 'WHEAT YIELD (Kg per ha)',
            'POTATOES AREA (1000 ha)'
        ]
        
        if not df.empty:
            for col in numeric_columns:
                if col in df.columns:
                    df[col] = pd.to_numeric(df[col], errors='coerce')
            
            # Rename columns to match crop recommender expectations
            df = df.rename(columns={
                'State Name': 'State',
                'Dist Name': 'District',
                'RICE AREA (1000 ha)': 'RICE_AREA',
                'RICE PRODUCTION (1000 tons)': 'RICE_PRODUCTION',
                'RICE YIELD (Kg per ha)': 'RICE_YIELD',
                'WHEAT AREA (1000 ha)': 'WHEAT_AREA',
                'WHEAT PRODUCTION (1000 tons)': 'WHEAT_PRODUCTION',
                'WHEAT YIELD (Kg per ha)': 'WHEAT_YIELD',
                'POTATOES AREA (1000 ha)': 'POTATO_AREA'
            })
            
            # Calculate potato yield as state average
            df['POTATO_YIELD'] = 0.0
            for state in df['State'].unique():
                state_data = df[df['State'] == state]
                if state_data['POTATO_AREA'].sum() > 0:
                    state_avg = state_data['POTATO_AREA'].mean() * 1000  # Convert to kg/ha
                    df.loc[df['State'] == state, 'POTATO_YIELD'] = state_avg
        
        return df
    
    def get_dataframe(self) -> pd.DataFrame:
        return self.df
    
    def search_district_data(self, district: str) -> List[Dict[str, Any]]:
        """Search for district data using blockchain's search functionality"""
        search_criteria = {'Dist Name': district}
        results = self.blockchain.search_transactions(search_criteria)
        
        # Convert results to list of dictionaries
        district_data = []
        for result in results:
            if isinstance(result, dict) and 'data' in result:
                data = result['data']
                # Convert numeric values to float
                for key in data:
                    if any(metric in key for metric in ['AREA', 'PRODUCTION', 'YIELD']):
                        try:
                            data[key] = float(data[key])
                        except (ValueError, TypeError):
                            pass
                district_data.append(data)
        
        return district_data
    
    def refresh(self):
        """Reload data from blockchain"""
        self.df = self._load_initial_data()
