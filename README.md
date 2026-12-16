# 03 — Fund Me

## Spec

A crowdfunding contract: anyone can contribute ETH, contributions are
recorded per address, and only the owner can withdraw the total. A
non-owner withdraw attempt and a zero contribution must revert.

## How it works

`src/FundMe.sol`:

- The deployer becomes the immutable owner (`i_owner`).
- `fund()` is `payable`. It reverts on a zero contribution, adds
  `msg.value` to `addressToAmountFunded[msg.sender]`, and pushes the
  sender into the `funders` array only the first time (no duplicates).
  It emits `Funded(funder, amount)`.
- Sending ETH directly to the contract address runs `receive()`, and
  calling a non-existent function with ETH runs `fallback()`. Both route
  into `fund()`, so plain transfers are recorded as contributions too.
- `withdraw()` can only be called by the owner — anyone else reverts with
  `FundMe__NotOwner`. It resets every funder's recorded amount, clears the
  `funders` array, sends the entire contract balance to the owner, and
  emits `Withdrawn(owner, amount)`.

Key ideas: `msg.sender` (who called), `msg.value` (ETH sent with the
call), `payable`, mappings + arrays for bookkeeping, custom errors, and
access control with an owner check.

## Run it

```bash
forge build
forge test
```

Deploy to a local chain (start `anvil` in a separate terminal first):

```bash
forge script script/DeployFundMe.s.sol \
  --rpc-url http://127.0.0.1:8545 \
  --broadcast \
  --private-key 0xac0974bec39a17e36ba4a6b4d238ff944bacb478cbed5efcae784d7bf4f2ff80
```

(The key above is Anvil's well-known first test account — local use only,
never use it on a real network.)
