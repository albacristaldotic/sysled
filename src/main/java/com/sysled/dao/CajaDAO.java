// src/main/java/com/sysled/dao/CajaDAO.java
package com.sysled.dao;

import com.sysled.config.DatabaseConfig;
import com.sysled.model.Caja;
import com.sysled.model.CajaMovimiento;
import java.math.BigDecimal;

import java.sql.*;
import java.util.ArrayList;
import java.util.List;

public class CajaDAO {
    
    public List<Caja> obtenerTodasLasCajas() throws SQLException {
        List<Caja> cajas = new ArrayList<>();
        String sql = "SELECT * FROM cajas ORDER BY nombre";
        
        // CAMBIO: Usar DatabaseConfig.getConnection() directamente
        try (Connection connection = DatabaseConfig.getConnection();
             Statement stmt = connection.createStatement();
             ResultSet rs = stmt.executeQuery(sql)) {
            
            while (rs.next()) {
                cajas.add(mapCaja(rs));
            }
        }
        return cajas;
    }

    public Caja obtenerCajaPorId(Long id) throws SQLException {
        String sql = "SELECT * FROM cajas WHERE id = ?";
        
        // CAMBIO: Usar DatabaseConfig.getConnection() directamente
        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement stmt = connection.prepareStatement(sql)) {
            
            stmt.setLong(1, id);
            try (ResultSet rs = stmt.executeQuery()) {
                if (rs.next()) {
                    return mapCaja(rs);
                }
            }
        }
        return null;
    }

    public boolean abrirCaja(Long cajaId, BigDecimal montoApertura, String observaciones, Long userId) throws SQLException {
        String sql = "UPDATE cajas SET estado = 'abierta', saldo_inicial = ?, saldo_actual = ?, " +
                    "total_ventas = 0, user_id = ?, fecha_apertura = NOW(), observaciones = ?, updated_at = NOW() " +
                    "WHERE id = ? AND estado = 'cerrada'";
        
        // CAMBIO: Usar DatabaseConfig.getConnection() directamente
        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement stmt = connection.prepareStatement(sql)) {
            
            stmt.setBigDecimal(1, montoApertura);
            stmt.setBigDecimal(2, montoApertura);
            stmt.setLong(3, userId);
            stmt.setString(4, observaciones);
            stmt.setLong(5, cajaId);
            
            return stmt.executeUpdate() > 0;
        }
    }

    public boolean cerrarCaja(Long cajaId, Long userId) throws SQLException {
        String sql = "UPDATE cajas SET estado = 'cerrada', fecha_cierre = NOW(), updated_at = NOW() " +
                    "WHERE id = ? AND estado = 'abierta'";
        
        // CAMBIO: Usar DatabaseConfig.getConnection() directamente
        try (Connection connection = DatabaseConfig.getConnection();
             PreparedStatement stmt = connection.prepareStatement(sql)) {
            
            stmt.setLong(1, cajaId);
            return stmt.executeUpdate() > 0;
        }
    }

    private Caja mapCaja(ResultSet rs) throws SQLException {
        Caja caja = new Caja();
        caja.setId(rs.getLong("id"));
        caja.setNombre(rs.getString("nombre"));
        caja.setEstado(rs.getString("estado"));
        caja.setSaldoInicial(rs.getBigDecimal("saldo_inicial"));
        caja.setSaldoActual(rs.getBigDecimal("saldo_actual"));
        caja.setTotalVentas(rs.getBigDecimal("total_ventas"));
        caja.setUserId(rs.getLong("user_id"));
        
        Timestamp apertura = rs.getTimestamp("fecha_apertura");
        if (apertura != null) caja.setFechaApertura(apertura.toLocalDateTime());
        
        Timestamp cierre = rs.getTimestamp("fecha_cierre");
        if (cierre != null) caja.setFechaCierre(cierre.toLocalDateTime());
        
        caja.setObservaciones(rs.getString("observaciones"));
        
        Timestamp createdAt = rs.getTimestamp("created_at");
        if (createdAt != null) caja.setCreatedAt(createdAt.toLocalDateTime());
        
        Timestamp updatedAt = rs.getTimestamp("updated_at");
        if (updatedAt != null) caja.setUpdatedAt(updatedAt.toLocalDateTime());
        
        return caja;
    }
}