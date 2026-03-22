from web3 import Web3

# Standard ERC20 ABI
ERC20_ABI = [
    {
        "constant": True,
        "inputs": [],
        "name": "name",
        "outputs": [{"name": "", "type": "string"}],
        "payable": False,
        "stateMutability": "view",
        "type": "function"
    },
    {
        "constant": True,
        "inputs": [],
        "name": "symbol",
        "outputs": [{"name": "", "type": "string"}],
        "payable": False,
        "stateMutability": "view",
        "type": "function"
    },
    {
        "constant": True,
        "inputs": [],
        "name": "decimals",
        "outputs": [{"name": "", "type": "uint8"}],
        "payable": False,
        "stateMutability": "view",
        "type": "function"
    },
    {
        "constant": True,
        "inputs": [{"name": "_owner", "type": "address"}],
        "name": "balanceOf",
        "outputs": [{"name": "balance", "type": "uint256"}],
        "payable": False,
        "stateMutability": "view",
        "type": "function"
    },
    {
        "constant": False,
        "inputs": [
            {"name": "_to", "type": "address"},
            {"name": "_value", "type": "uint256"}
        ],
        "name": "transfer",
        "outputs": [{"name": "", "type": "bool"}],
        "payable": False,
        "stateMutability": "nonpayable",
        "type": "function"
    }
]

class ERC20Token:
    def __init__(self, address, web3_instance):
        self.address = Web3.to_checksum_address(address)
        self.web3 = web3_instance
        self.contract = self.web3.eth.contract(address=self.address, abi=ERC20_ABI)
    
    def get_name(self):
        return self.contract.functions.name().call()
    
    def get_symbol(self):
        return self.contract.functions.symbol().call()
    
    def get_decimals(self):
        return self.contract.functions.decimals().call()
    
    def get_balance(self, address):
        try:
            balance = self.contract.functions.balanceOf(Web3.to_checksum_address(address)).call()
            decimals = self.get_decimals()
            # Convert balance from wei to token units
            balance_in_tokens = float(balance) / (10 ** decimals)
            print(f"Raw balance: {balance}, Decimals: {decimals}, Converted balance: {balance_in_tokens}")  # Debug log
            return balance_in_tokens
        except Exception as e:
            print(f"Error getting balance: {str(e)}")
            raise
    
    def transfer(self, from_address, private_key, to_address, amount):
        to_address = Web3.to_checksum_address(to_address)
        from_address = Web3.to_checksum_address(from_address)
        decimals = self.get_decimals()
        amount_in_wei = int(amount * (10 ** decimals))
        
        # Get nonce
        nonce = self.web3.eth.get_transaction_count(from_address)
        
        # Build transaction
        transaction = self.contract.functions.transfer(
            to_address,
            amount_in_wei
        ).build_transaction({
            'chainId': self.web3.eth.chain_id,
            'gas': 100000,  # Adjust gas as needed
            'gasPrice': self.web3.eth.gas_price,
            'nonce': nonce,
        })
        
        # Sign and send transaction
        signed_txn = self.web3.eth.account.sign_transaction(transaction, private_key)
        # Send raw transaction
        tx_hash = self.web3.eth.send_raw_transaction(signed_txn.raw_transaction)
        # Wait for transaction receipt
        tx_receipt = self.web3.eth.wait_for_transaction_receipt(tx_hash)
        
        # Return transaction hash as hexadecimal string
        return self.web3.to_hex(tx_receipt['transactionHash'])
