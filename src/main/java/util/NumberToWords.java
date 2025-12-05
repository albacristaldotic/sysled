package util;

public class NumberToWords {

    private static final String[] UNIDADES = {
        "", "UNO", "DOS", "TRES", "CUATRO", "CINCO", "SEIS", "SIETE", "OCHO", "NUEVE"
    };

    private static final String[] DIEZ_A_DIECINUEVE = {
        "DIEZ", "ONCE", "DOCE", "TRECE", "CATORCE", "QUINCE",
        "DIECISÉIS", "DIECISIETE", "DIECIOCHO", "DIECINUEVE"
    };

    private static final String[] DECENAS = {
        "", "", "VEINTE", "TREINTA", "CUARENTA", "CINCUENTA",
        "SESENTA", "SETENTA", "OCHENTA", "NOVENTA"
    };

    private static final String[] CENTENAS = {
        "", "CIENTO", "DOSCIENTOS", "TRESCIENTOS", "CUATROCIENTOS",
        "QUINIENTOS", "SEISCIENTOS", "SETECIENTOS", "OCHOCIENTOS", "NOVECIENTOS"
    };

    // === MÉTODO ÚNICO QUE ACEPTA CUALQUIER TIPO ===
    public static String convertirNumero(Object valor) {
        if (valor == null) {
            return "SON: CERO GUARANÍES";
        }
        
        try {
            long numero;
            
            if (valor instanceof Number) {
                numero = ((Number) valor).longValue();
            } else if (valor instanceof String) {
                String str = ((String) valor).trim();
                if (str.isEmpty()) return "SON: CERO GUARANÍES";
                numero = Long.parseLong(str);
            } else {
                numero = Long.parseLong(valor.toString().trim());
            }
            
            // Procesar el número
            if (numero == 0) {
                return "SON: CERO GUARANÍES";
            }

            if (numero > 999_999_999) {
                return "SON: NÚMERO DEMASIADO GRANDE";
            }

            String letras = convertirNumeroALetras(numero).trim();
            return "SON: " + letras + " GUARANÍES";
            
        } catch (NumberFormatException e) {
            return "SON: NÚMERO INVÁLIDO";
        } catch (Exception e) {
            return "SON: ERROR EN CONVERSIÓN";
        }
    }

    // === CONVERSIÓN GENERAL ===
    private static String convertirNumeroALetras(long numero) {
        if (numero == 0) return "CERO";

        StringBuilder sb = new StringBuilder();

        // Millones
        if (numero >= 1_000_000) {
            long millones = numero / 1_000_000;
            if (millones == 1) {
                sb.append("UN MILLÓN ");
            } else {
                sb.append(convertirCentenas((int) millones)).append(" MILLONES ");
            }
            numero %= 1_000_000;
        }

        // Miles
        if (numero >= 1000) {
            long miles = numero / 1000;
            if (miles == 1) {
                sb.append("MIL ");
            } else {
                sb.append(convertirCentenas((int) miles)).append(" MIL ");
            }
            numero %= 1000;
        }

        // Centenas, decenas y unidades
        if (numero > 0) {
            sb.append(convertirCentenas((int) numero));
        }

        return sb.toString().trim();
    }

    // === CENTENAS, DECENAS Y UNIDADES ===
    private static String convertirCentenas(int numero) {
        if (numero == 0) return "";
        if (numero == 100) return "CIEN";

        StringBuilder sb = new StringBuilder();

        int centenas = numero / 100;
        int resto = numero % 100;

        if (centenas > 0) {
            sb.append(CENTENAS[centenas]).append(" ");
        }

        if (resto >= 10 && resto <= 19) {
            sb.append(DIEZ_A_DIECINUEVE[resto - 10]);
        } else {
            int decenas = resto / 10;
            int unidades = resto % 10;

            if (decenas > 0) {
                sb.append(DECENAS[decenas]);
                if (decenas == 2 && unidades > 0) {
                    sb.append("I");
                } else if (decenas > 2 && unidades > 0) {
                    sb.append(" Y ");
                } else {
                    sb.append(" ");
                }
            }

            if (unidades > 0) {
                sb.append(UNIDADES[unidades]);
            }
        }

        return sb.toString().trim();
    }
}