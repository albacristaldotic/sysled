// src/main/java/com/sysled/controller/CajaServlet.java
package com.sysled.controller;

import com.sysled.dao.CajaDAO;
import com.sysled.dao.CajaMovimientoDAO;
import com.sysled.model.Caja;
import com.sysled.model.CajaMovimiento;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.fasterxml.jackson.datatype.jsr310.JavaTimeModule;
import com.fasterxml.jackson.databind.SerializationFeature;

import javax.servlet.*;
import javax.servlet.http.*;
import javax.servlet.annotation.*;
import java.io.IOException;
import java.math.BigDecimal;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

@WebServlet(name = "CajaServlet", urlPatterns = {"/caja/api/*"})
public class CajaServlet extends HttpServlet {
    private CajaDAO cajaDAO;
    private CajaMovimientoDAO movimientoDAO;
    private ObjectMapper objectMapper;

    @Override
    public void init() throws ServletException {
        cajaDAO = new CajaDAO();
        movimientoDAO = new CajaMovimientoDAO();
        objectMapper = new ObjectMapper();
        objectMapper.registerModule(new JavaTimeModule());
        objectMapper.disable(SerializationFeature.WRITE_DATES_AS_TIMESTAMPS);
    }

    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try {
            String pathInfo = request.getPathInfo();
            
            if (pathInfo == null || pathInfo.equals("/")) {
                // Obtener todas las cajas
                List<Caja> cajas = cajaDAO.obtenerTodasLasCajas();
                objectMapper.writeValue(response.getWriter(), cajas);
                
            } else if (pathInfo.matches("/\\d+/movimientos")) {
                // Obtener movimientos de una caja específica
                Long cajaId = Long.parseLong(pathInfo.split("/")[1]);
                List<CajaMovimiento> movimientos = movimientoDAO.obtenerMovimientosPorCaja(cajaId);
                objectMapper.writeValue(response.getWriter(), movimientos);
                
            } else {
                // Obtener caja por ID
                Long cajaId = Long.parseLong(pathInfo.substring(1));
                Caja caja = cajaDAO.obtenerCajaPorId(cajaId);
                
                if (caja != null) {
                    objectMapper.writeValue(response.getWriter(), caja);
                } else {
                    response.setStatus(HttpServletResponse.SC_NOT_FOUND);
                    Map<String, String> error = new HashMap<>();
                    error.put("error", "Caja no encontrada");
                    objectMapper.writeValue(response.getWriter(), error);
                }
            }
            
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            Map<String, String> error = new HashMap<>();
            error.put("error", "Error al procesar la solicitud: " + e.getMessage());
            objectMapper.writeValue(response.getWriter(), error);
            e.printStackTrace();
        }
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        try {
            String pathInfo = request.getPathInfo();
            
            if ("/abrir".equals(pathInfo)) {
                Map<String, Object> data = objectMapper.readValue(request.getReader(), Map.class);
                
                Long cajaId = Long.valueOf(data.get("cajaId").toString());
                BigDecimal monto = new BigDecimal(data.get("monto").toString());
                String observaciones = (String) data.get("observaciones");
                Long userId = Long.valueOf(data.get("userId").toString());
                
                boolean exito = cajaDAO.abrirCaja(cajaId, monto, observaciones, userId);
                
                if (exito) {
                    // Registrar movimiento de apertura
                    Caja caja = cajaDAO.obtenerCajaPorId(cajaId);
                    CajaMovimiento movimiento = new CajaMovimiento(
                        cajaId, "apertura", monto, 
                        "Apertura de caja - " + observaciones,
                        BigDecimal.ZERO, monto, userId
                    );
                    movimientoDAO.registrarMovimiento(movimiento);
                    
                    Map<String, Object> result = new HashMap<>();
                    result.put("success", true);
                    result.put("message", "Caja abierta exitosamente");
                    objectMapper.writeValue(response.getWriter(), result);
                    
                } else {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    Map<String, Object> result = new HashMap<>();
                    result.put("success", false);
                    result.put("message", "No se pudo abrir la caja. Verifique que esté cerrada.");
                    objectMapper.writeValue(response.getWriter(), result);
                }
                
            } else if ("/cerrar".equals(pathInfo)) {
                Map<String, Object> data = objectMapper.readValue(request.getReader(), Map.class);
                
                Long cajaId = Long.valueOf(data.get("cajaId").toString());
                Long userId = Long.valueOf(data.get("userId").toString());
                
                boolean exito = cajaDAO.cerrarCaja(cajaId, userId);
                
                if (exito) {
                    // Registrar movimiento de cierre
                    Caja caja = cajaDAO.obtenerCajaPorId(cajaId);
                    CajaMovimiento movimiento = new CajaMovimiento(
                        cajaId, "cierre", BigDecimal.ZERO, 
                        "Cierre de caja",
                        caja.getSaldoActual(), caja.getSaldoActual(), userId
                    );
                    movimientoDAO.registrarMovimiento(movimiento);
                    
                    Map<String, Object> result = new HashMap<>();
                    result.put("success", true);
                    result.put("message", "Caja cerrada exitosamente");
                    objectMapper.writeValue(response.getWriter(), result);
                    
                } else {
                    response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
                    Map<String, Object> result = new HashMap<>();
                    result.put("success", false);
                    result.put("message", "No se pudo cerrar la caja. Verifique que esté abierta.");
                    objectMapper.writeValue(response.getWriter(), result);
                }
            }
            
        } catch (Exception e) {
            response.setStatus(HttpServletResponse.SC_INTERNAL_SERVER_ERROR);
            Map<String, String> error = new HashMap<>();
            error.put("error", "Error al procesar la solicitud: " + e.getMessage());
            objectMapper.writeValue(response.getWriter(), error);
            e.printStackTrace();
        }
    }
}