package com.fintrack.expensetracker.entity;

import com.fintrack.expensetracker.entity.enums.BudgetPeriod;
import jakarta.persistence.*;
import lombok.*;

import java.math.BigDecimal;
import java.time.LocalDate;

/**
 * A spending limit for a given category over a defined period.
 *
 * <p>{@code spentAmount} is a denormalised cached value, recalculated
 * whenever a qualifying transaction is saved. This avoids expensive
 * aggregate queries on the hot read path.
 */
@Entity
@Table(name = "budgets")
@Getter
@Setter
@NoArgsConstructor
@AllArgsConstructor
@Builder
public class Budget extends BaseEntity {

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "user_id", nullable = false,
                foreignKey = @ForeignKey(name = "fk_budgets_user"))
    private User user;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "category_id", nullable = false,
                foreignKey = @ForeignKey(name = "fk_budgets_category"))
    private Category category;

    @Column(name = "limit_amount", nullable = false, precision = 19, scale = 4)
    private BigDecimal limitAmount;

    /** Denormalised: updated by BudgetService when a transaction is saved/deleted. */
    @Column(name = "spent_amount", nullable = false, precision = 19, scale = 4)
    @Builder.Default
    private BigDecimal spentAmount = BigDecimal.ZERO;

    @Enumerated(EnumType.STRING)
    @Column(nullable = false, length = 15)
    private BudgetPeriod period;

    @Column(name = "start_date", nullable = false)
    private LocalDate startDate;

    @Column(name = "end_date", nullable = false)
    private LocalDate endDate;

    // ── Derived helpers ──────────────────────────────────────────────────────────

    public BigDecimal getRemainingAmount() {
        return limitAmount.subtract(spentAmount);
    }

    public boolean isExceeded() {
        return spentAmount.compareTo(limitAmount) > 0;
    }

    public double getUtilisationPercent() {
        if (limitAmount.compareTo(BigDecimal.ZERO) == 0) return 0;
        return spentAmount.divide(limitAmount, 4, java.math.RoundingMode.HALF_UP)
                          .multiply(BigDecimal.valueOf(100))
                          .doubleValue();
    }
}
