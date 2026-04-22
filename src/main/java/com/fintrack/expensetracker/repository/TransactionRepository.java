package com.fintrack.expensetracker.repository;

import com.fintrack.expensetracker.entity.Transaction;
import com.fintrack.expensetracker.entity.enums.TransactionType;
import org.springframework.data.domain.Page;
import org.springframework.data.domain.Pageable;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.stereotype.Repository;

import java.math.BigDecimal;
import java.time.LocalDate;
import java.util.Optional;
import java.util.UUID;

@Repository
public interface TransactionRepository extends JpaRepository<Transaction, UUID> {

    Page<Transaction> findByAccountIdOrderByTransactionDateDesc(UUID accountId, Pageable pageable);

    @Query("""
        SELECT t FROM Transaction t
        WHERE t.account.user.id = :userId
        AND (:accountId IS NULL OR t.account.id = :accountId)
        AND (:categoryId IS NULL OR t.category.id = :categoryId)
        AND (:type IS NULL OR t.type = :type)
        AND (:from IS NULL OR t.transactionDate >= :from)
        AND (:to IS NULL OR t.transactionDate <= :to)
        ORDER BY t.transactionDate DESC
        """)
    Page<Transaction> findByFilters(
            UUID userId,
            UUID accountId,
            UUID categoryId,
            TransactionType type,
            LocalDate from,
            LocalDate to,
            Pageable pageable
    );

    @Query("""
        SELECT COALESCE(SUM(t.amount), 0) FROM Transaction t
        WHERE t.account.id = :accountId
        AND t.category.id = :categoryId
        AND t.type = 'DEBIT'
        AND t.transactionDate BETWEEN :from AND :to
        """)
    BigDecimal sumDebitsByCategoryAndPeriod(UUID accountId, UUID categoryId, LocalDate from, LocalDate to);

    boolean existsByAccountIdAndReference(UUID accountId, String reference);

    Optional<Transaction> findByIdAndAccountUserId(UUID id, UUID userId);
}
