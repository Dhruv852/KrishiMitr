from typing import Dict, Any, List, Optional
from decimal import Decimal

class DataValidator:
    def __init__(self):
        self.required_fields = [
            'Dist Code', 'Year', 'State Code', 'State Name', 'Dist Name',
            'RICE AREA (1000 ha)', 'RICE PRODUCTION (1000 tons)', 'RICE YIELD (Kg per ha)',
            'WHEAT AREA (1000 ha)', 'WHEAT PRODUCTION (1000 tons)', 'WHEAT YIELD (Kg per ha)',
            'POTATOES AREA (1000 ha)'
        ]
        self.numeric_fields = [
            'RICE AREA (1000 ha)', 'RICE PRODUCTION (1000 tons)', 'RICE YIELD (Kg per ha)',
            'WHEAT AREA (1000 ha)', 'WHEAT PRODUCTION (1000 tons)', 'WHEAT YIELD (Kg per ha)',
            'POTATOES AREA (1000 ha)'
        ]
    
    def validate_transaction_data(self, data: Dict[str, Any]) -> tuple[bool, Optional[str]]:
        # Check required fields
        for field in self.required_fields:
            if field not in data:
                return False, f"Missing required field: {field}"
        
        # Validate numeric fields
        for field in self.numeric_fields:
            try:
                value = data[field]
                if value == '':
                    continue
                float_val = float(value)
                if float_val < 0:
                    return False, f"Negative value not allowed for field: {field}"
            except ValueError:
                return False, f"Invalid numeric value for field: {field}"
        
        # Validate year format
        try:
            year = int(data['Year'])
            if year < 1900 or year > 2100:
                return False, f"Invalid year value: {year}"
        except ValueError:
            return False, "Invalid year format"
        
        # Validate state and district codes
        try:
            state_code = int(data['State Code'])
            dist_code = int(data['Dist Code'])
            if state_code < 1 or dist_code < 1:
                return False, "Invalid state or district code"
        except ValueError:
            return False, "Invalid state or district code format"
        
        # Validate yield calculations
        if self._is_valid_number(data['RICE AREA (1000 ha)']) and \
           self._is_valid_number(data['RICE PRODUCTION (1000 tons)']) and \
           self._is_valid_number(data['RICE YIELD (Kg per ha)']):
            area = Decimal(str(data['RICE AREA (1000 ha)']))
            production = Decimal(str(data['RICE PRODUCTION (1000 tons)']))
            yield_value = Decimal(str(data['RICE YIELD (Kg per ha)']))
            
            if area > 0:
                calculated_yield = (production * 1000) / area  # Convert tons to kg
                if abs(calculated_yield - yield_value) > Decimal('100'):  # Allow small difference due to rounding
                    return False, "Rice yield calculation mismatch"
        
        return True, None
    
    def _is_valid_number(self, value: Any) -> bool:
        if isinstance(value, (int, float)):
            return True
        if isinstance(value, str):
            try:
                float(value)
                return True
            except ValueError:
                return False
        return False
    
    def validate_update(self, old_data: Dict[str, Any], new_data: Dict[str, Any]) -> tuple[bool, Optional[str]]:
        # Ensure immutable fields aren't changed
        immutable_fields = ['Dist Code', 'Year', 'State Code', 'State Name', 'Dist Name']
        for field in immutable_fields:
            if field in new_data and old_data.get(field) != new_data.get(field):
                return False, f"Cannot modify immutable field: {field}"
        
        # Validate new data format and values
        return self.validate_transaction_data(new_data)
    
    def validate_batch(self, transactions: List[Dict[str, Any]]) -> List[tuple[int, str]]:
        errors = []
        for i, transaction in enumerate(transactions):
            is_valid, error = self.validate_transaction_data(transaction)
            if not is_valid:
                errors.append((i, error or "Unknown validation error"))
        return errors

