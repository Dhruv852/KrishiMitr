from django.urls import path
from .metamask import WalletDetailsView
from .tokens import TokenDetailsView, TokenTransferView
from .views import RecommendCropView

urlpatterns = [
    path('blockchain/wallet-details/', WalletDetailsView.as_view(), name='wallet-details'),
    path('blockchain/token-details/', TokenDetailsView.as_view(), name='token-details'),
    path('blockchain/token-transfer/', TokenTransferView.as_view(), name='token-transfer'),
    path('recommend/crop/<str:district>/', RecommendCropView.as_view(), name='recommend-crop'),
]
