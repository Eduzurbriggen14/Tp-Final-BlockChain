#!/bin/bash
RPC="https://eth-sepolia.g.alchemy.com/v2/OX8eJlPfobfW-VNCkhWRfRFQoKYjA7Jx"
CONTRACT="0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5"

# Verificar tokenURI en blockchain
echo "Verificando tokenURI del NFT #0 en el contrato..."
URI_HEX=$(cast call $CONTRACT "tokenURI(uint256)" 0 --rpc-url $RPC)
echo "Raw output (hex): $URI_HEX"
echo ""
echo "Decodificado:"
python -c "print(bytes.fromhex('${URI_HEX:2}').decode('utf-8').split('\\x00')[0])"

# Verificar que el archivo exista en Pinata
echo ""
echo "Verificando acceso a metadatos en Pinata..."
curl -s https://gateway.pinata.cloud/ipfs/bafybeiapns4h4qxdh7zjlsb5tgjcz7yusg35im7zh3vklqrskokarxbnlq/0.json | python -m json.tool
