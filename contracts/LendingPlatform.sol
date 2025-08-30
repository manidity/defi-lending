// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "./StableCoin.sol";

contract LendingPlatform {
    StableCoin public stableCoin;
    uint public constant COLLATERAL_RATIO = 150; // 150%
    uint public constant LIQUIDATION_RATIO = 110; // 110%
    uint public constant INTEREST_RATE_PER_BLOCK = 1; // Simplified interest per block

    struct Borrower {
        uint collateralETH;
        uint debt;
        uint lastInterestBlock;
    }

    mapping(address => Borrower) public borrowers;

    event CollateralDeposited(address indexed borrower, uint amount);
    event LoanBorrowed(address indexed borrower, uint amount);
    event LoanRepaid(address indexed borrower, uint amount);
    event CollateralWithdrawn(address indexed borrower, uint amount);
    event LoanLiquidated(address indexed borrower);

    constructor(address _stableCoin) {
        stableCoin = StableCoin(_stableCoin);
    }

    // Deposit ETH as collateral
    function depositCollateral() external payable {
        Borrower storage borrower = borrowers[msg.sender];
        accrueInterest(msg.sender);
        borrower.collateralETH += msg.value;
        emit CollateralDeposited(msg.sender, msg.value); // Emit event
    }

    // Borrow stablecoin against collateral
    function borrow(uint amount) external {
        Borrower storage borrower = borrowers[msg.sender];
        accrueInterest(msg.sender);

        uint maxBorrow = (borrower.collateralETH * 1e18 * 100) / COLLATERAL_RATIO; // in wei
        require(borrower.debt + amount <= maxBorrow, "Exceeds max borrow limit");

        borrower.debt += amount;
        stableCoin.mint(msg.sender, amount);
        borrower.lastInterestBlock = block.number;
        emit LoanBorrowed(msg.sender, amount); // Emit event
    }

    // Repay loan
    function repay(uint amount) external {
        Borrower storage borrower = borrowers[msg.sender];
        accrueInterest(msg.sender);
        require(borrower.debt >= amount, "Repay amount exceeds debt");

        stableCoin.transferFrom(msg.sender, address(this), amount);
        borrower.debt -= amount;
        borrower.lastInterestBlock = block.number;
        emit LoanRepaid(msg.sender, amount); // Emit event
    }

    // Withdraw collateral if safe
    function withdrawCollateral(uint amount) external {
        Borrower storage borrower = borrowers[msg.sender];
        accrueInterest(msg.sender);
        require(borrower.collateralETH >= amount, "Not enough collateral");

        uint maxBorrow = (borrower.collateralETH - amount) * 1e18 * 100 / COLLATERAL_RATIO;
        require(borrower.debt <= maxBorrow, "Cannot withdraw, loan undercollateralized");

        borrower.collateralETH -= amount;
        payable(msg.sender).transfer(amount); // Transfer ETH to the borrower
        borrower.lastInterestBlock = block.number;
        emit CollateralWithdrawn(msg.sender, amount); // Emit event
    }

    // Liquidate undercollateralized loans
    function liquidate(address borrowerAddr) external {
        Borrower storage borrower = borrowers[borrowerAddr];
        accrueInterest(borrowerAddr);

        uint collateralValue = borrower.collateralETH * 1e18; // wei
        uint debtWithInterest = borrower.debt;

        uint liquidationThreshold = collateralValue * LIQUIDATION_RATIO / 100;
        require(debtWithInterest * COLLATERAL_RATIO > liquidationThreshold, "Loan is healthy");

        // Liquidator seizes collateral, debt wiped
        payable(msg.sender).transfer(borrower.collateralETH);
        borrower.collateralETH = 0;
        borrower.debt = 0;
        borrower.lastInterestBlock = block.number;
        emit LoanLiquidated(borrowerAddr); // Emit event
    }

    // Calculate and accrue interest on debt
    function accrueInterest(address borrowerAddr) internal {
        Borrower storage borrower = borrowers[borrowerAddr];
        if (borrower.debt == 0) {
            borrower.lastInterestBlock = block.number;
            return;
        }
        uint blocksPassed = block.number - borrower.lastInterestBlock;
        uint interest = borrower.debt * INTEREST_RATE_PER_BLOCK * blocksPassed / 10000;
        borrower.debt += interest;
        borrower.lastInterestBlock = block.number;
    }





   
}
