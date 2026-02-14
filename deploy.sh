#!/bin/bash

# deploy.sh - Script de deployment para blockchain

# Cargar variables del .env
export SEPOLIA_RPC_URL="https://eth-sepolia.g.alchemy.com/v2/OX8eJlPfobfW-VNCkhWRfRFQoKYjA7Jx"
export PRIVATE_KEY="0x42878270628c9893911bbe5f5210846251f3acbee0dc80d8b0b8e71bdb5c2bc9"
export ETHERSCAN_API_KEY="Z5PBS32VIVY699FCIUAYC8SMZVFEFRD1WG"

# Direcciones
CONTRACT_CCNFT="0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5"
CONTRACT_BUSD="0x74aea2d17279Cd24B685e3Eb367Ac14d4A0BdA4D"
FUNDS_COLLECTOR="0x3DaEeA66074e196B084Dbb4B4e283f3Bb49DecCf"
FEES_COLLECTOR="0x3DaEeA66074e196B084Dbb4B4e283f3Bb49DecCf"

echo "1. Deployando BUSD..."
# forge script script/DeployBUSD.s.sol:DeployBUSD --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast -vvvv --verify --etherscan-api-key $ETHERSCAN_API_KEY

echo "2. Deployando CCNFT..."
# forge script script/DeployCCNFT.s.sol:DeployCCNFT --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY --broadcast -vvvv --verify --etherscan-api-key $ETHERSCAN_API_KEY

echo "2.5 Verificando contratos en Etherscan..."
forge verify-contract $CONTRACT_CCNFT src/CCNFT.sol:CCNFT --etherscan-api-key $ETHERSCAN_API_KEY --chain-id 11155111 || echo "CCNFT ya verificado o en proceso"
forge verify-contract $CONTRACT_BUSD src/BUSD.sol:BUSD --etherscan-api-key $ETHERSCAN_API_KEY --chain-id 11155111 || echo "BUSD ya verificado o en proceso"

echo "3. Configurando FundsToken..."
cast send $CONTRACT_CCNFT "setFundsToken(address)" $CONTRACT_BUSD --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo "4. Configurando FundsCollector..."
cast send $CONTRACT_CCNFT "setFundsCollector(address)" $FUNDS_COLLECTOR --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo "5. Configurando FeesCollector..."
cast send $CONTRACT_CCNFT "setFeesCollector(address)" $FEES_COLLECTOR --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo "6. Configurando variables requeridas..."
cast send $CONTRACT_CCNFT "setMaxValueToRaise(uint256)" 100000000000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
cast send $CONTRACT_CCNFT "setCanBuy(bool)" true --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
cast send $CONTRACT_CCNFT "setMaxBatchCount(uint16)" 8 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY
cast send $CONTRACT_CCNFT "setBuyFee(uint16)" 10 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo "7. Estableciendo BaseURI..."
cast send $CONTRACT_CCNFT "setBaseURI(string)" "https://gateway.pinata.cloud/ipfs/bafybeiapns4h4qxdh7zjlsb5tgjcz7yusg35im7zh3vklqrskokarxbnlq/" --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo "8. Agregando valores válidos..."
cast send $CONTRACT_CCNFT "addValidValues(uint256)" 24000000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo "9. Aprobando fondos..."
cast send $CONTRACT_BUSD "approve(address, uint256)" $CONTRACT_CCNFT 100000000000000000000000000 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo "10. Comprando NFT..."
cast send $CONTRACT_CCNFT "buy(uint256, uint256)" 24000000000000000000000 1 --rpc-url $SEPOLIA_RPC_URL --private-key $PRIVATE_KEY

echo ""
echo "✅ ¡Deployment completado!"
echo ""
echo "📋 Próximos pasos:"
echo "1. Verifica tu NFT en Etherscan:"
echo "   https://sepolia.etherscan.io/address/$CONTRACT_CCNFT"
echo ""
echo "2. Importa el NFT en Metamask:"
echo "   Contract: $CONTRACT_CCNFT"
echo "   Token ID: 1"
echo ""
echo "3. Si los contratos aún no están verificados, ejecuta:"
echo "   forge verify-contract $CONTRACT_CCNFT src/CCNFT.sol:CCNFT --etherscan-api-key $ETHERSCAN_API_KEY --chain-id 11155111"
echo "   forge verify-contract $CONTRACT_BUSD src/BUSD.sol:BUSD --etherscan-api-key $ETHERSCAN_API_KEY --chain-id 11155111"
