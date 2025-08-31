module kampus_token::kampus_coin {
    use sui::coin::{Self, Coin, TreasuryCap};
    use sui::url::{Self, Url};

    // === STRUCTS ===

    // One Time Witness untuk inisialisasi token
    public struct KAMPUS_COIN has drop {}

    // === INIT FUNCTION ===
    fun init(witness: KAMPUS_COIN, ctx: &mut TxContext) {
        // Metadata token
        let (treasury_cap, metadata) = coin::create_currency<KAMPUS_COIN>(
            witness,
            9, // Decimals
            b"KAMPUS", // Symbol
            b"Kampus Token", // Name
            b"Kampus Token v1.1", // Description
            option::some<Url>(
                url::new_unsafe_from_bytes(
                    b"https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQj9EtCxM4IduTgGZHesEsfY64h6bk6KDaQlQ&s",
                ),
            ), // Icon URL
            ctx,
        );

        // Transfer treasury ke deployer untuk kontrol minting
        transfer::public_transfer(treasury_cap, tx_context::sender(ctx));

        // Freeze metadata (tidak bisa diubah lagi)
        transfer::public_freeze_object(metadata);
    }

    // === MINTING FUNCTIONS ===

    // Mint token baru (hanya pemilik treasury)
    public fun mint(
        treasury_cap: &mut TreasuryCap<KAMPUS_COIN>,
        amount: u64,
        recipient: address,
        ctx: &mut TxContext,
    ) {
        // Mint coin
        let coin = coin::mint(treasury_cap, amount, ctx);

        // Transfer ke recipient
        transfer::public_transfer(coin, recipient);
    }

    // Burn token (destroy coin)
    public fun burn(treasury_cap: &mut TreasuryCap<KAMPUS_COIN>, coin: Coin<KAMPUS_COIN>) {
        coin::burn(treasury_cap, coin);
    }
}

module kampus_token::advanced_kampus_coin {
    use sui::coin::{Self, Coin, TreasuryCap};
    use sui::url::{Self, Url};

    // === STRUCTS ===

    // One Time Witness
    public struct ADVANCED_KAMPUS_COIN has drop {}

    // Admin capability
    public struct AdminCap has key, store {
        id: UID,
    }

    // Treasury management object
    public struct Treasury has key {
        id: UID,
        treasury_cap: TreasuryCap<ADVANCED_KAMPUS_COIN>,
        total_supply: u64,
        minting_enabled: bool,
        admin: address,
    }

    // Minting event
    public struct TokenMinted has copy, drop {
        amount: u64,
        recipient: address,
    }

    // Burning event
    public struct TokenBurned has copy, drop {
        amount: u64,
        burner: address,
    }

    // === ERROR CONSTANTS ===
    const EMINTING_DISABLED: u64 = 0;
    const ENOT_AUTHORIZED: u64 = 1;
    const EINSUFFICIENT_BALANCE: u64 = 2;

    // === INIT FUNCTION ===
    fun init(witness: ADVANCED_KAMPUS_COIN, ctx: &mut TxContext) {
        // Create currency
        let (treasury_cap, metadata) = coin::create_currency<ADVANCED_KAMPUS_COIN>(
            witness,
            9, // 9 decimals
            b"AKAMPUS", // Symbol
            b"Advanced Kampus Token", // Name
            b"Advanced token dengan admin control", // Description
            option::some<Url>(url::new_unsafe_from_bytes(b"https://kampus.io/advanced.png")),
            ctx,
        );

        // Create admin capability
        let admin_cap = AdminCap {
            id: object::new(ctx),
        };

        // Create treasury management
        let treasury = Treasury {
            id: object::new(ctx),
            treasury_cap,
            total_supply: 0,
            minting_enabled: true,
            admin: tx_context::sender(ctx),
        };

        // Transfer admin cap to deployer
        transfer::public_transfer(admin_cap, tx_context::sender(ctx));

        // Share treasury for public access
        transfer::share_object(treasury);

        // Freeze metadata
        transfer::public_freeze_object(metadata);
    }

    // === ADMIN FUNCTIONS ===

    // Toggle minting on/off (hanya admin)
    public fun toggle_minting(_: &AdminCap, treasury: &mut Treasury) {
        treasury.minting_enabled = !treasury.minting_enabled;
    }

    // Mint token dengan kontrol admin
    public fun mint_tokens(
        _: &AdminCap,
        treasury: &mut Treasury,
        amount: u64,
        recipient: address,
        ctx: &mut TxContext,
    ) {
        // Cek apakah minting enabled
        assert!(treasury.minting_enabled, EMINTING_DISABLED);

        // Mint coin
        let coin = coin::mint(&mut treasury.treasury_cap, amount, ctx);

        // Update total supply
        treasury.total_supply = treasury.total_supply + amount;

        // Emit event
        sui::event::emit(TokenMinted {
            amount,
            recipient,
        });

        // Transfer ke recipient
        transfer::public_transfer(coin, recipient);
    }

    // Batch mint untuk multiple recipients
    public fun batch_mint(
        admin_cap: &AdminCap,
        treasury: &mut Treasury,
        recipients: vector<address>,
        amounts: vector<u64>,
        ctx: &mut TxContext,
    ) {
        assert!(treasury.minting_enabled, EMINTING_DISABLED);
        assert!(vector::length(&recipients) == vector::length(&amounts), 100);

        let mut i = 0;
        let len = vector::length(&recipients);

        while (i < len) {
            let recipient = *vector::borrow(&recipients, i);
            let amount = *vector::borrow(&amounts, i);

            mint_tokens(admin_cap, treasury, amount, recipient, ctx);
            i = i + 1;
        };
    }

    // === PUBLIC FUNCTIONS ===

    // Burn token (siapa saja bisa burn token mereka)
    public fun burn_tokens(
        treasury: &mut Treasury,
        coin: Coin<ADVANCED_KAMPUS_COIN>,
        ctx: &TxContext,
    ) {
        let amount = coin::value(&coin);

        // Burn coin
        coin::burn(&mut treasury.treasury_cap, coin);

        // Update total supply
        treasury.total_supply = treasury.total_supply - amount;

        // Emit event
        sui::event::emit(TokenBurned {
            amount,
            burner: tx_context::sender(ctx),
        });
    }

    // Split coin menjadi beberapa bagian
    public fun split_coin(
        coin: &mut Coin<ADVANCED_KAMPUS_COIN>,
        split_amount: u64,
        ctx: &mut TxContext,
    ): Coin<ADVANCED_KAMPUS_COIN> {
        assert!(coin::value(coin) >= split_amount, EINSUFFICIENT_BALANCE);
        coin::split(coin, split_amount, ctx)
    }

    // Join multiple coins menjadi satu
    public fun join_coins(
        coin1: &mut Coin<ADVANCED_KAMPUS_COIN>,
        coin2: Coin<ADVANCED_KAMPUS_COIN>,
    ) {
        coin::join(coin1, coin2)
    }

    // === VIEW FUNCTIONS ===

    // Get treasury info
    public fun get_treasury_info(treasury: &Treasury): (u64, bool, address) {
        (treasury.total_supply, treasury.minting_enabled, treasury.admin)
    }

    // Get coin value
    public fun get_coin_value(coin: &Coin<ADVANCED_KAMPUS_COIN>): u64 {
        coin::value(coin)
    }

    // Check if minting enabled
    public fun is_minting_enabled(treasury: &Treasury): bool {
        treasury.minting_enabled
    }
}
