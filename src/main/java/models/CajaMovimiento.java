package models;

import java.math.BigDecimal;
import java.time.LocalDateTime;

public class CajaMovimiento {
    private Long id;
    private Long cajaId;
    private String tipo; // apertura, ingreso, egreso, cierre
    private BigDecimal monto;
    private String concepto;
    private BigDecimal saldoAnterior;
    private BigDecimal saldoPosterior;
    private Long userId;
    private LocalDateTime createdAt;
    
    // Constructores
    public CajaMovimiento() {}
    
    public CajaMovimiento(Long cajaId, String tipo, BigDecimal monto, String concepto,
                         BigDecimal saldoAnterior, BigDecimal saldoPosterior, Long userId) {
        this.cajaId = cajaId;
        this.tipo = tipo;
        this.monto = monto;
        this.concepto = concepto;
        this.saldoAnterior = saldoAnterior;
        this.saldoPosterior = saldoPosterior;
        this.userId = userId;
    }
    
    // Getters y Setters...
    public Long getId() { return id; }
    public void setId(Long id) { this.id = id; }
    
    public Long getCajaId() { return cajaId; }
    public void setCajaId(Long cajaId) { this.cajaId = cajaId; }
    
    public String getTipo() { return tipo; }
    public void setTipo(String tipo) { this.tipo = tipo; }
    
    public BigDecimal getMonto() { return monto; }
    public void setMonto(BigDecimal monto) { this.monto = monto; }
    
    public String getConcepto() { return concepto; }
    public void setConcepto(String concepto) { this.concepto = concepto; }
    
    public BigDecimal getSaldoAnterior() { return saldoAnterior; }
    public void setSaldoAnterior(BigDecimal saldoAnterior) { this.saldoAnterior = saldoAnterior; }
    
    public BigDecimal getSaldoPosterior() { return saldoPosterior; }
    public void setSaldoPosterior(BigDecimal saldoPosterior) { this.saldoPosterior = saldoPosterior; }
    
    public Long getUserId() { return userId; }
    public void setUserId(Long userId) { this.userId = userId; }
    
    public LocalDateTime getCreatedAt() { return createdAt; }
    public void setCreatedAt(LocalDateTime createdAt) { this.createdAt = createdAt; }
}