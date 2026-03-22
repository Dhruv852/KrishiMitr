# Ethereum Network Configuration
INFURA_PROJECT_ID = 'f699cb34e4034aa1b8889c3c0a14782e'

# Chain IDs
ETHEREUM_MAINNET_ID = 1
ETHEREUM_GOERLI_ID = 5
ETHEREUM_SEPOLIA_ID = 11155111

# Default Network (you can change this to any test network)
DEFAULT_NETWORK = 'sepolia'  # Options: mainnet, goerli, sepolia

# Network URLs
NETWORK_URLS = {
    'mainnet': f'https://mainnet.infura.io/v3/{INFURA_PROJECT_ID}',
    'goerli': f'https://goerli.infura.io/v3/{INFURA_PROJECT_ID}',
    'sepolia': f'https://sepolia.infura.io/v3/{INFURA_PROJECT_ID}',
}

# Contract Addresses (if you have any smart contracts)
CONTRACT_ADDRESSES = {
    "mainnet": {
        # "YOUR_CONTRACT_NAME": "CONTRACT_ADDRESS"
    },
    "goerli": {
        # "YOUR_CONTRACT_NAME": "CONTRACT_ADDRESS"
    },
    "sepolia": {
        # "YOUR_CONTRACT_NAME": "CONTRACT_ADDRESS"
    }
}
