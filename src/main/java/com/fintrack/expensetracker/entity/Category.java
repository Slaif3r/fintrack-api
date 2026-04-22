package com.fintrack.expensetracker.entity;

import com.fintrack.expensetracker.entity.enums.TransactionType;
import jakarta.persistence.*;
import lombok.*;

/**
 * Expense / income category. A null user_id means it's a system-provided
 * category (seeded via Flyway). User-created categories are scoped to
 * their owner and invisible to other users.
 */
@Entity
@Table(name = "categories")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Category extends BaseEntity {

    /**
     * Nullable: system categories have no owner.
     */
    @ManyToOne(fetch = FetchType.LAZY)
    @JoinColumn(name = "user_id",
                foreignKey = @ForeignKey(name = "fk_categories_user"))
    private User user;

    @Column(nullable = false, length = 80)
    private String name;

    /**
     * Whether transactions in this category are typically money in or money out.
     */
    @Enumerated(EnumType.STRING)
    @Column(name = "transaction_type", nullable = false, length = 10)
    private TransactionType transactionType;

    /** Hex colour for UI representation (e.g. "#FF5733"). */
    @Column(length = 7)
    private String color;

    /** Icon identifier (e.g. Lucide icon name: "shopping-cart"). */
    @Column(length = 50)
    private String icon;

    @Column(name = "is_system", nullable = false)
    @Builder.Default
    private boolean isSystem = false;
}
