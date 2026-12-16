# TP Final - BlockChain NFT Project

## 📋 Descripción General

Este proyecto implementa contratos ERC-721 y ERC-20 para interactuar en Ethereum Sepolia, usando **Foundry** como framework de desarrollo. Los metadatos de los NFTs se almacenan en **IPFS**; el proyecto incluye archivos de ejemplo en `metadata/`.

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
| **Alchemy** | Proveedor RPC de ejemplo para conectar con Sepolia |
| **Etherscan** | Explorador de blockchain con API V2 para verificación |
| **Pinata (IPFS)** | Almacenamiento descentralizado de metadatos |
| **Metamask** | Wallet para interactuar con los contratos |

---

## 📦 Requisitos Previos

Necesitas tener instalado Foundry y Git. Los comandos de esta guía usan sintaxis de Bash; en Windows puedes ejecutarlos desde Git Bash o WSL.

```bash
# Instalar Foundry
curl -L https://foundry.paradigm.xyz | bash
foundryup

# Verificar instalación
forge --version
cast --version
```

---

## 🔧 Configuración Inicial

### 1. Clonar y preparar el proyecto

```bash
git clone <URL_DEL_REPOSITORIO>
cd Tp-Final-BlockChain
git submodule update --init --recursive
```

Si ya tienes el repositorio, ejecuta `git submodule update --init --recursive` desde su raíz para obtener Foundry Std y OpenZeppelin.

### 2. Configurar `.env`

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
  - Usa la private key de una wallet de prueba de Metamask y nunca una clave con fondos reales.
  - ⚠️ **NUNCA** la compartas o subas a Git
  
- **ETHERSCAN_API_KEY (V2)**:
  - Ve a [Etherscan](https://etherscan.io/apis)
  - Crea una nueva API Key
  - Copia el token V2

El repositorio ya incluye un `.gitignore` que excluye `.env` y artefactos locales. No subas el archivo `.env` a Git.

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

Guarda la dirección que Foundry muestre al completar el despliegue. No reutilices direcciones de ejemplos: cambian entre despliegues.

Los scripts de despliegue no guardan las direcciones en el código. Para los comandos manuales de esta guía, asígnala en tu terminal:

```bash
export CONTRACT_BUSD=0xDIRECCION_DEL_BUSD
```

### Paso 3: Deploy del contrato CCNFT

```bash
forge script script/DeployCCNFT.s.sol:DeployCCNFT \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY \
  --broadcast -vvvv \
  --verify \
  --etherscan-api-key $ETHERSCAN_API_KEY
```

Guarda también la dirección que Foundry muestre para CCNFT:

```bash
export CONTRACT_CCNFT=0xDIRECCION_DEL_CCNFT
```

Si vas a usar los targets de configuración del `Makefile`, actualiza allí las direcciones desplegadas.

El contrato BUSD mintea 10 millones de tokens al desplegador. Usa esa misma wallet para comprar, o transfiere BUSD a la wallet compradora antes de aprobarlos.

Define las dos direcciones de cobro que quieras usar. Deben ser direcciones válidas distintas de cero:

```bash
export FUNDS_COLLECTOR=0xDIRECCION_DEL_RECOLECTOR_DE_FONDOS
export FEES_COLLECTOR=0xDIRECCION_DEL_RECOLECTOR_DE_COMISIONES
```

### Paso 4: Configurar FundsToken (BUSD)

```bash
cast send $CONTRACT_CCNFT \
  "setFundsToken(address)" \
  $CONTRACT_BUSD \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 5: Configurar FundsCollector

```bash
cast send $CONTRACT_CCNFT \
  "setFundsCollector(address)" \
  $FUNDS_COLLECTOR \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 6: Configurar FeesCollector

```bash
cast send $CONTRACT_CCNFT \
  "setFeesCollector(address)" \
  $FEES_COLLECTOR \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 7: Configurar variables requeridas

```bash
# MaxValueToRaise (100 millones de BUSD, con 18 decimales)
cast send $CONTRACT_CCNFT \
  "setMaxValueToRaise(uint256)" \
  100000000000000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY

# Habilitar compras
cast send $CONTRACT_CCNFT \
  "setCanBuy(bool)" \
  true \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY

# MaxBatchCount (máximo 8 NFTs por transacción)
cast send $CONTRACT_CCNFT \
  "setMaxBatchCount(uint16)" \
  8 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY

# Fee de compra (10 = 0.1%)
cast send $CONTRACT_CCNFT \
  "setBuyFee(uint16)" \
  10 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

Este es el límite máximo acumulado; el suministro de 10 millones de BUSD del contrato limita las compras reales a un valor menor.

### Paso 8: Establecer BaseURI (Pinata - **IMPORTANTE**)

```bash
# Usa el CID de la carpeta que contiene los archivos JSON.
cast send $CONTRACT_CCNFT \
  "setBaseURI(string)" \
  "https://gateway.pinata.cloud/ipfs/<METADATA_CID>/" \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

**Ver BaseURI configurado:**
```bash
cast call $CONTRACT_CCNFT \
  "baseURI()" \
  --rpc-url $SEPOLIA_RPC_URL
```

### Paso 9: Agregar valores válidos para las compras

```bash
cast send $CONTRACT_CCNFT \
  "addValidValues(uint256)" \
  24000000000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 10: Aprobar fondos BUSD

```bash
cast send $CONTRACT_BUSD \
  "approve(address, uint256)" \
  $CONTRACT_CCNFT \
  24024000000000000000000 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

### Paso 11: Comprar NFT

```bash
cast send $CONTRACT_CCNFT \
  "buy(uint256, uint256)" \
  24000000000000000000000 \
  1 \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

En un despliegue nuevo, el primer NFT tiene ID `0` (los IDs empiezan en cero). Con el valor de ejemplo, también se cobra una comisión de compra del 0,1%; la aprobación debe cubrir el precio y esa comisión.

---

## 📍 BaseURI y Pinata (IPFS)

### ¿Qué es el BaseURI?

El `baseURI` es la URL base que el contrato usa para construir el `tokenURI` de cada NFT.

**Ejemplo:**
- BaseURI: `https://gateway.pinata.cloud/ipfs/<METADATA_CID>/`
- Token ID: `0`
- TokenURI resultante: `https://gateway.pinata.cloud/ipfs/<METADATA_CID>/0.json`

### ¿Por qué Pinata (IPFS)?

1. **Direccionamiento por contenido**: Cada archivo se identifica por su CID.
2. **Integridad verificable**: Si cambia el contenido, cambia el CID.
3. **Económico**: Mucho más barato que almacenar datos en blockchain
4. **Disponibilidad**: Depende de que el contenido siga fijado (pinned) en IPFS o accesible mediante un gateway.

### Estructura de carpetas en Pinata

```
metadata/ (sube esta carpeta a Pinata y usa el CID resultante)
├── 0.json (TokenURI del NFT #0)
├── 1.json (TokenURI del NFT #1)
```

### Estructura de un JSON de metadatos

```json
{
  "name": "CCNFT #0",
  "description": "NFT de la colección académica CCNFT.",
  "image": "https://gateway.pinata.cloud/ipfs/<IMAGE_CID>",
  "attributes": [
    {
      "trait_type": "Collection",
      "value": "CCNFT"
    },
    {
      "trait_type": "Value",
      "value": "24000 BUSD"
    }
  ]
}
```

### Cambiar BaseURI

Para actualizar el baseURI después del deploy, usa el CID de la carpeta de metadatos y conserva la barra final:

```bash
cast send $CONTRACT_CCNFT \
  "setBaseURI(string)" \
  "https://gateway.pinata.cloud/ipfs/<METADATA_CID>/" \
  --rpc-url $SEPOLIA_RPC_URL \
  --private-key $PRIVATE_KEY
```

---

## 🔍 Verificación y Testing

### Ver información del NFT

```bash
# Ver el TokenURI del primer NFT (ID 0)
cast call $CONTRACT_CCNFT \
  "tokenURI(uint256)" \
  0 \
  --rpc-url $SEPOLIA_RPC_URL

# Ver dueño de un NFT
cast call $CONTRACT_CCNFT \
  "ownerOf(uint256)" \
  0 \
  --rpc-url $SEPOLIA_RPC_URL

# Ver cantidad total de NFTs
cast call $CONTRACT_CCNFT \
  "totalSupply()" \
  --rpc-url $SEPOLIA_RPC_URL

# Ver saldo BUSD
cast call $CONTRACT_BUSD \
  "balanceOf(address)" \
  $FUNDS_COLLECTOR \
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
   - **Contract Address**: la dirección de CCNFT que desplegaste
   - **Token ID**: `0` para el primer NFT
4. Click en **"Import"**

### 2. Ver en Etherscan

Ve a `https://sepolia.etherscan.io/address/<DIRECCION_CCNFT>` para consultar el contrato desplegado.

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
│   └── 1.json
├── .gitmodules
├── foundry.toml
├── Makefile
└── README.md
```

---

## 🛠 Scripts útiles (Makefile)

```bash
# Ejecutar tests con reporte de gas
make runtest

# Deploy y verificación en Sepolia
make deployCCNFT
make deployBUSD
```

También puedes usar `forge build`, `forge test -vvv` y `forge coverage` directamente. Los targets de configuración del Makefile usan las direcciones allí definidas; los comandos de despliegue usan las variables de `.env`.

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
   cast call $CONTRACT_CCNFT "baseURI()" --rpc-url $SEPOLIA_RPC_URL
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
3. Revisa que la versión de Solidity usada sea compatible con `pragma ^0.8.19` y coincida con la del despliegue

---

## 📄 Licencia

Este proyecto está bajo licencia MIT.

---

**Última actualización:** Diciembre 2026
