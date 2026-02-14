# TP Final - BlockChain NFT Project

## 📋 Descripción General

Este proyecto implementa un sistema completo de NFTs (ERC-721) en la blockchain de Ethereum (Sepolia testnet) usando **Foundry** como framework de desarrollo. Los metadatos de los NFTs se almacenan en **IPFS (Pinata)**, permitiendo un almacenamiento descentralizado y sostenible.

El proyecto incluye dos contratos principales:
- **CCNFT**: Contrato ERC-721 para la creación y gestión de NFTs
- **BUSD**: Token ERC-20 para las transacciones de compra

---

## 🛠 Tecnologías Utilizadas

| Tecnología | Descripción |
|-----------|-----------|
| **Foundry** | Framework para desarrollo, testing y deployment de smart contracts |
| **Solidity ^0.8.19** | Lenguaje de programación para smart contracts |
| **OpenZeppelin Contracts** | Librerías seguras y auditadas para ERC-721 y ERC-20 |
| **Sepolia Testnet** | Red de prueba de Ethereum para desarrollo |
| **Alchemy** | Proveedor RPC para conectar con Sepolia |
| **Etherscan** | Explorador de blockchain con API V2 para verificación |
| **Pinata (IPFS)** | Almacenamiento descentralizado de metadatos |
| **Metamask** | Wallet para interactuar con los contratos |

---

## 📦 Requisitos Previos

Necesitas tener instalado:

```bash
# 1. Node.js y npm
node --version  # v18+
npm --version

# 2. Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# 3. Verificar instalación
forge --version
cast --version
```

---

## 🔧 Configuración Inicial

### 1. Clonar o preparar el proyecto

```bash
cd Tu-Proyecto-Blockchain
```

### 2. Crear archivo `.env`

Crea un archivo `.env` en la raíz del proyecto con las siguientes variables:

```bash
SEPOLIA_RPC_URL="https://eth-sepolia.g.alchemy.com/v2/TU_ALCHEMY_KEY"
PRIVATE_KEY="0xTU_PRIVATE_KEY"
ETHERSCAN_API_KEY="TU_ETHERSCAN_V2_API_KEY"
```

**Cómo obtener cada variable:**

- **SEPOLIA_RPC_URL**: 
  - Ve a [Alchemy](https://www.alchemy.com/)
  - Crea una app para Sepolia testnet
  - Copia la URL HTTP
  
- **PRIVATE_KEY**: 
  - Exporta tu private key desde Metamask (sin el 0x inicial, agrega después)
  - ⚠️ **NUNCA** la compartas o subas a Git
  
- **ETHERSCAN_API_KEY (V2)**:
  - Ve a [Etherscan](https://etherscan.io/apis)
  - Crea una nueva API Key
  - Copia el token V2

### 3. Crear archivo `.gitignore`

```bash
.env
node_modules/
broadcast/
cache/
out/
```

### 4. Instalar dependencias

```bash
npm install
# O si usas yarn:
yarn install

# Usar Foundry para instalar librerías Solidity
forge install
```

---

## 🚀 Proceso de Deploy Paso a Paso

### Paso 0: Compilar los contratos

```bash
forge build
```

Este comando compila todos los contratos en `src/` y genera los artefactos en `out/`.

### Paso 1: Obtener ETH de prueba (Sepolia faucet)

Ve a [Sepolia Faucet](https://www.alchemy.com/faucets/ethereum-sepolia) y obtén ETH de prueba para tu wallet.

### Paso 2: Deploy del contrato BUSD

```bash
forge script script/DeployBUSD.s.sol:DeployBUSD \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast -vvvv \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

**Output esperado:**
```
Deployed contract: 0x74aea2d17279Cd24B685e3Eb367Ac14d4A0BdA4D
```

Actualiza la variable `CONTRACT_BUSD` en tu script de deploy con esta dirección.

### Paso 3: Deploy del contrato CCNFT

```bash
forge script script/DeployCCNFT.s.sol:DeployCCNFT \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast -vvvv \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

**Output esperado:**
```
Deployed contract: 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5
```

Actualiza la variable `CONTRACT_CCNFT` en tu script.

### Paso 4: Configurar FundsToken (BUSD)

```bash
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setFundsToken(address)" \
  0x74aea2d17279Cd24B685e3Eb367Ac14d4A0BdA4D \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 5: Configurar FundsCollector

```bash
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setFundsCollector(address)" \
  0x3DaEeA66074e196B084Dbb4B4e283f3Bb49DecCf \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 6: Configurar FeesCollector

```bash
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setFeesCollector(address)" \
  0x3DaEeA66074e196B084Dbb4B4e283f3Bb49DecCf \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 7: Configurar variables requeridas

```bash
# MaxValueToRaise (100 millones en wei)
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setMaxValueToRaise(uint256)" \
  100000000000000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY

# Habilitar compras
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setCanBuy(bool)" \
  true \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY

# MaxBatchCount (máximo 8 NFTs por transacción)
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setMaxBatchCount(uint16)" \
  8 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY

# Fee de compra (10 = 0.1%)
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setBuyFee(uint16)" \
  10 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 8: Establecer BaseURI (Pinata - **IMPORTANTE**)

```bash
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setBaseURI(string)" \
  "https://gateway.pinata.cloud/ipfs/bafybeibmlg77aezgoyhhr5mly4c6rzao6wy4edlgyd5tzmsbwy64buja4m/" \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

**Ver BaseURI configurado:**
```bash
cast call 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "baseURI()" \
  --rpc-url $SEPOLIA_RPC_URL
```

### Paso 9: Agregar valores válidos para las compras

```bash
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "addValidValues(uint256)" \
  24000000000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 10: Aprobar fondos BUSD

```bash
cast send 0x74aea2d17279Cd24B685e3Eb367Ac14d4A0BdA4D \
  "approve(address, uint256)" \
  0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  100000000000000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 11: Comprar NFT

```bash
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "buy(uint256, uint256)" \
  24000000000000000000000 \
  1 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

---

## 📍 BaseURI y Pinata (IPFS)

### ¿Qué es el BaseURI?

El `baseURI` es la URL base que el contrato usa para construir el `tokenURI` de cada NFT.

**Ejemplo:**
- BaseURI: `https://gateway.pinata.cloud/ipfs/bafybeibmlg77aezgoyhhr5mly4c6rzao6wy4edlgyd5tzmsbwy64buja4m/`
- Token ID: `1`
- TokenURI resultante: `https://gateway.pinata.cloud/ipfs/bafybeibmlg77aezgoyhhr5mly4c6rzao6wy4edlgyd5tzmsbwy64buja4m/1.json`

### ¿Por qué Pinata (IPFS)?

1. **Descentralizado**: Los datos no se pierden si un servidor cae
2. **Inmutable**: Los archivos tienen un hash IPFS único
3. **Económico**: Mucho más barato que almacenar datos en blockchain
4. **Compatible**: Soportado por wallets como Metamask

### Estructura de carpetas en Pinata

```
metadata/ (CID: bafybeibmlg77aezgoyhhr5mly4c6rzao6wy4edlgyd5tzmsbwy64buja4m)
├── 0.json (TokenURI del NFT #0)
├── 1.json (TokenURI del NFT #1)
├── 2.json (TokenURI del NFT #2)
├── 3.json (TokenURI del NFT #3)
```

### Estructura de un JSON de metadatos

```json
{
  "name": "NFT #1",
  "description": "NFT - Blockchain",
  "image": "https://gateway.pinata.cloud/ipfs/bafybeibz3srzishy7bbnk2gmfxkos7x44mtkpoi35wmrps2dqwhktxq6kq/2.png",
  "value": 100,
  "attributes": [
    {
      "trait_type": "Valor",
      "value": "100 BUSD"
    },
    {
      "trait_type": "Tipo",
      "value": "Bronze"
    }
  ]
}
```

### Cambiar BaseURI

Para actualizar el baseURI después del deploy:

```bash
cast send 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "setBaseURI(string)" \
  "https://gateway.pinata.cloud/ipfs/NUEVO_CID/" \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

---

## 🔍 Verificación y Testing

### Ver información del NFT

```bash
# Ver el TokenURI de un NFT
cast call 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "tokenURI(uint256)" \
  1 \
  --rpc-url $SEPOLIA_RPC_URL

# Ver dueño de un NFT
cast call 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "ownerOf(uint256)" \
  1 \
  --rpc-url $SEPOLIA_RPC_URL

# Ver cantidad total de NFTs
cast call 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 \
  "totalSupply()" \
  --rpc-url $SEPOLIA_RPC_URL

# Ver saldo BUSD
cast call 0x74aea2d17279Cd24B685e3Eb367Ac14d4A0BdA4D \
  "balanceOf(address)" \
  0x3DaEeA66074e196B084Dbb4B4e283f3Bb49DecCf \
  --rpc-url $SEPOLIA_RPC_URL
```

### Ejecutar tests

```bash
forge test -vvv
```

### Ver coverage de tests

```bash
forge coverage
```

---

## 📱 Usar NFTs en Metamask

### 1. Importar NFT manualmente

1. Abre Metamask → pestaña **NFTs**
2. Click en **"Import NFT"**
3. Completa:
   - **Contract Address**: `0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5`
   - **Token ID**: `1` (o el ID que quieras)
4. Click en **"Import"**

### 2. Ver en Etherscan

Ve a: https://sepolia.etherscan.io/address/0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5

Pestaña **"NFTs"** para ver todos los NFTs del contrato.

---

## 🔐 Seguridad

**⚠️ IMPORTANTE:**

- **NUNCA** compartas tu `PRIVATE_KEY`
- **NUNCA** hagas commit del archivo `.env` a Git
- Usa variables de entorno en producción
- Revisa los permisos antes de aprobar tokens
- Verifica direcciones dos veces antes de enviar fondos

---

## 📝 Estructura del Proyecto

```
Tp-Final-BlockChain/
├── src/
│   ├── CCNFT.sol        # Contrato ERC-721
│   └── BUSD.sol         # Contrato ERC-20
├── script/
│   ├── DeployBUSD.s.sol
│   └── DeployCCNFT.s.sol
├── test/
│   └── CCNFT.t.sol
├── lib/
│   ├── forge-std/
│   └── openzeppelin-contracts/
├── metadata/
│   ├── 0.json
│   ├── 1.json
│   ├── 2.json
│   └── 3.json
├── .env
├── foundry.toml
├── Makefile
└── deploy.sh
```

---

## 🛠 Scripts útiles (Makefile)

```bash
# Compilar
make build

# Ver gas report
make gas-report

# Ejecutar tests
make test

# Deploy en Sepolia (desde Makefile)
make deploy-ccnft
make deploy-busd
```

---

## 🔗 Enlaces útiles

- **Etherscan Sepolia**: https://sepolia.etherscan.io/
- **Sepolia Faucet**: https://www.alchemy.com/faucets/ethereum-sepolia
- **Metamask**: https://metamask.io/
- **Pinata**: https://www.pinata.cloud/
- **Foundry Book**: https://book.getfoundry.sh/

---

## ❓ Troubleshooting

### El NFT no muestra imagen en Metamask

1. Verifica que el BaseURI esté configurado correctamente:
   ```bash
   cast call 0x92e975F1F5Ff8aE4Ab8638a5CA1D5f330eaCECa5 "baseURI()" --rpc-url $SEPOLIA_RPC_URL
   ```

2. Verifica que la imagen sea accesible públicamente (no 403 o 404)

3. Intenta remover y reimportar el NFT en Metamask

### La transacción de compra falla

1. Verifica que tengas suficiente ETH de Sepolia para gas
2. Verifica que hayas aprobado suficientes BUSD
3. Verifica que `canBuy` está en `true`

### El deploy no verifica en Etherscan

1. Espera unos minutos (Etherscan tarda en indexar)
2. Verifica que tu API Key sea V2 válida
3. Revisa que Solidity ^0.8.19 sea la versión compilada

---

## 📄 Licencia

Este proyecto está bajo licencia MIT.

---

**Última actualización:** Febrero 2026
