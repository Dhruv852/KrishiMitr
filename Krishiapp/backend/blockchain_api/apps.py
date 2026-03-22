from django.apps import AppConfig

class BlockchainApiConfig(AppConfig):
    default_auto_field = 'django.db.models.BigAutoField'
    name = 'blockchain_api'
    
    def ready(self):
        # Import the signals module to ensure signals are registered
        import blockchain_api.signals

