package com.fintrack.expensetracker.entity;

import com.fintrack.expensetracker.entity.enums.TransactionType;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * A single financial movement against an account.
 *
 * <p>Key design decisions:
 * <ul>
 *   <li>{@code amount} is always positive; direction is encoded in {@code type}.</li>
 *   <li>{@code transactionDate} is the actual business date (may differ from {@code createdAt}
 *       for imported/backdated transactions).</li>
 *   <li>{@code reference} stores an external ID (bank ref, import ID) for idempotent imports.</li>
 * </ul>
 */
@Entity
@Table(
    name = "transactions",
    indexes = {
        @Index(name = "idx_transactions_account_date",  columnList = "account_id, transaction_date"),
        @Index(name = "idx_transactions_category",      columnList = "category_id"),
        @Index(name = "idx_transactions_reference",     columnList = "reference")
    }
)
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Transaction extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "account_id", nullable = false,
                foreignKey = @ForeignKey(name = "fk_transactions_account"))
    private Account account;

    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "category_id",
                foreignKey = @ForeignKey(name = "fk_transactions_category"))
    private Category category;

    /** Always positive. Use {@code type} to determine direction. */
    @Column(nullable = false, precision = 19, scale = 4)
    private BigDecimal amount;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 10)
    private TransactionType type;

    @Column(length = 255)
    private String description;

    /**
     * Optional external reference (e.g. bank transaction ID).
     * Unique per account to prevent duplicate imports.
     */
    @Column(length = 100)
    private String reference;

    @Column(name = "transaction_date", nullable = false)
    private LocalDate transactionDate;
}
