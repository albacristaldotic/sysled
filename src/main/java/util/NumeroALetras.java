package util;

import java.text.DecimalFormat;

public class NumeroALetras {

    private static final String[] UNIDADES = {
        "", "uno", "dos", "tres", "cuatro", "cinco",
        "seis", "siete", "ocho", "nueve", "diez", "once",
        "doce", "trece", "catorce", "quince", "dieciséis",
        "diecisiete", "dieciocho", "diecinueve", "veinte"
    };

    private static final String[] DECENAS = {
        "", "", "veinte", "treinta", "cuarenta", "cincuenta",
        "sesenta", "setenta", "ochenta", "noventa"
    };

    private static final String[] CENTENAS = {
        "", "ciento", "doscientos", "trescientos", "cuatrocientos",
        "quinientos", "seiscientos", "setecientos", "ochocientos", "novecientos"
    };

    public static String convertir(double numero) {
        if (numero == 0) return "cero guaraníes";
        long parteEntera = (long) numero;
        return convertirNumero((int) parteEntera).trim() + " guaraníes";
    }

    private static String convertirNumero(int numero) {
        if (numero <= 20) return UNIDADES[numero];
        if (numero < 100)
            return DECENAS[numero / 10] + ((numero % 10 != 0) ? " y " + UNIDADES[numero % 10] : "");
        if (numero < 1000)
            return CENTENAS[numero / 100] + ((numero % 100 != 0) ? " " + convertirNumero(numero % 100) : "");
        if (numero < 1000000)
            return convertirNumero(numero / 1000) + " mil" + ((numero % 1000 != 0) ? " " + convertirNumero(numero % 1000) : "");
        return String.valueOf(numero);
    }
}
