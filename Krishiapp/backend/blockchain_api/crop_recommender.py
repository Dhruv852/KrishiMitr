import pandas as pd
from typing import Dict, Any, Optional

class CropRecommender:
    def __init__(self, data_provider):
        self.prices = {
            'RICE': 25,  # ₹25/kg
            'WHEAT': 20,  # ₹20/kg
            'POTATO': 10  # ₹10/kg
        }
        self.data_provider = data_provider
        self.df = data_provider.get_dataframe()
        self.preprocess_data()

    def preprocess_data(self):
        # Rename columns for easier access
        self.df = self.df.rename(columns={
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
        self.df['POTATO_YIELD'] = 0.0
        for state in self.df['State'].unique():
            state_data = self.df[self.df['State'] == state]
            if state_data['POTATO_AREA'].sum() > 0:
                state_avg = state_data['POTATO_AREA'].mean() * 1000  # Convert to kg/ha
                self.df.loc[self.df['State'] == state, 'POTATO_YIELD'] = state_avg

    def calculate_crop_score(self, data: Dict[str, Any], crop: str) -> float:
        if crop == 'POTATO':
            potato_yield = float(data.get('POTATO_YIELD', 0))
            if potato_yield == 0:
                return 0
            return potato_yield * self.prices[crop] / 1000
        
        # For rice and wheat
        yield_key = f'{crop} YIELD (Kg per ha)'
        if yield_key not in data:
            return 0
        
        try:
            crop_yield = float(data[yield_key])
            return crop_yield * self.prices[crop] / 1000
        except (ValueError, TypeError):
            return 0

    def recommend_crop(self, district_query: str) -> Dict[str, str]:
        try:
            # First try using blockchain search
            if hasattr(self.data_provider, 'search_district_data'):
                district_data = self.data_provider.search_district_data(district_query)
                if district_data:
                    # Use the most recent data
                    latest_data = district_data[-1]
                    scores = {}
                    for crop in ['RICE', 'WHEAT', 'POTATO']:
                        scores[crop] = self.calculate_crop_score(latest_data, crop)
                    
                    recommended_crop = max(scores.items(), key=lambda x: x[1])[0]
                    yield_key = f'{recommended_crop} YIELD (Kg per ha)'
                    crop_yield = float(latest_data.get(yield_key, 0))
                    
                    return {
                        'District': latest_data['Dist Name'],
                        'Recommended_Crop': recommended_crop.capitalize(),
                        'Yield': f'{crop_yield:.0f} kg/ha',
                        'Expected_Price': f'₹{self.prices[recommended_crop]}/kg'
                    }
            
            # Fallback to DataFrame if blockchain search not available
            district_data = self.df[self.df['District'].str.lower() == district_query.lower()].iloc[0]
            scores = {}
            for crop in ['RICE', 'WHEAT', 'POTATO']:
                scores[crop] = self.calculate_crop_score(district_data.to_dict(), crop)

            recommended_crop = max(scores.items(), key=lambda x: x[1])[0]
            crop_yield = float(district_data[f'{recommended_crop}_YIELD'])
            
            return {
                'District': district_data['District'],
                'Recommended_Crop': recommended_crop.capitalize(),
                'Yield': f'{crop_yield:.0f} kg/ha',
                'Expected_Price': f'₹{self.prices[recommended_crop]}/kg'
            }

        except (IndexError, KeyError):
            return {'Error': f'District "{district_query}" not found'}

