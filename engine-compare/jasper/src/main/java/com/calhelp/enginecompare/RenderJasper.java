package com.calhelp.enginecompare;

import net.sf.jasperreports.engine.JRException;
import net.sf.jasperreports.engine.JRParameter;
import net.sf.jasperreports.engine.JasperCompileManager;
import net.sf.jasperreports.engine.JasperFillManager;
import net.sf.jasperreports.engine.JasperPrint;
import net.sf.jasperreports.engine.JasperReport;
import net.sf.jasperreports.engine.data.JsonDataSource;
import net.sf.jasperreports.engine.export.JRPdfExporter;
import net.sf.jasperreports.export.SimpleExporterInput;
import net.sf.jasperreports.export.SimpleOutputStreamExporterOutput;
import net.sf.jasperreports.export.SimplePdfExporterConfiguration;

import java.io.ByteArrayInputStream;
import java.io.File;
import java.io.IOException;
import java.io.OutputStream;
import java.math.BigDecimal;
import java.nio.file.Files;
import java.nio.file.Path;
import java.nio.file.StandardCopyOption;
import java.text.ParseException;
import java.text.SimpleDateFormat;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Locale;
import java.util.Map;
import java.util.stream.Stream;

/**
 * Füllt eine Jasper-Vorlage für den Engine-Vergleich auf demselben Weg wie
 * der report-runner (calServer-yii, {@code ReportProcessor} für ein
 * hochgeladenes Paket mit {@code dataSourceType=json}).
 *
 * <pre>
 * java -cp "target/classes:target/lib/*" com.calhelp.enginecompare.RenderJasper \
 *     --package DAKKS-JSON-SAMPLE --main main_reports/dakks-json-sample.jrxml \
 *     --data sample-data.json --out jasper.pdf --locale de-DE [--select results] \
 *     [Name=Wert ...]
 * </pre>
 *
 * Das Paket wird in einen leeren Ordner kopiert, ohne mitgelieferte
 * {@code .jasper}-Dateien (der Runner verwirft sie aus Uploads), und dort aus
 * den JRXML übersetzt. So füllt der Vergleich, was im Repository steht, und
 * nicht eine alte Übersetzung.
 */
public final class RenderJasper {

    private RenderJasper() {
    }

    public static void main(String[] args) throws Exception {
        Map<String, String> opts = new HashMap<>();
        Map<String, String> params = new HashMap<>();
        for (int i = 0; i < args.length; i++) {
            String a = args[i];
            if (a.startsWith("--")) {
                if (i + 1 >= args.length) {
                    throw new IllegalArgumentException("Wert fehlt für " + a);
                }
                opts.put(a.substring(2), args[++i]);
            } else {
                int eq = a.indexOf('=');
                if (eq <= 0) {
                    throw new IllegalArgumentException("Parameter ohne '=': " + a);
                }
                params.put(a.substring(0, eq), a.substring(eq + 1));
            }
        }
        Path source = Path.of(require(opts, "package"));
        String mainRel = require(opts, "main");
        Path data = Path.of(require(opts, "data"));
        Path out = Path.of(require(opts, "out"));
        Locale locale = Locale.forLanguageTag(opts.getOrDefault("locale", "de-DE"));
        String select = opts.get("select");

        Path work = Files.createTempDirectory("engine-compare-jasper-");
        try {
            Path root = work.resolve(source.getFileName().toString());
            copyWithoutCompiled(source, root);
            File main = root.resolve(mainRel).toFile();

            JasperReport report = compile(main);
            compileAllUnder(root);

            Map<String, Object> parameters = new HashMap<>(params);
            convertParameterTypes(parameters, report);
            parameters.put("SUBREPORT_DIR", main.getParentFile().getAbsolutePath() + File.separator);
            parameters.put("Reportpath", root.toAbsolutePath().toString());
            parameters.put(JRParameter.REPORT_LOCALE, locale);

            byte[] json = Files.readAllBytes(data);
            JsonDataSource ds = select == null || select.isBlank()
                    ? new JsonDataSource(new ByteArrayInputStream(json))
                    : new JsonDataSource(new ByteArrayInputStream(json), select.trim());
            JasperPrint print = JasperFillManager.fillReport(report, parameters, ds);

            Files.createDirectories(out.toAbsolutePath().getParent());
            try (OutputStream os = Files.newOutputStream(out)) {
                exportPdf(print, locale, os);
            }
        } finally {
            deleteRecursively(work);
        }
    }

    private static String require(Map<String, String> opts, String key) {
        String v = opts.get(key);
        if (v == null || v.isBlank()) {
            throw new IllegalArgumentException("--" + key + " fehlt");
        }
        return v;
    }

    private static void copyWithoutCompiled(Path from, Path to) throws IOException {
        try (Stream<Path> paths = Files.walk(from)) {
            for (Path p : (Iterable<Path>) paths::iterator) {
                Path target = to.resolve(from.relativize(p).toString());
                if (Files.isDirectory(p)) {
                    Files.createDirectories(target);
                } else if (!p.getFileName().toString().endsWith(".jasper")) {
                    Files.copy(p, target, StandardCopyOption.REPLACE_EXISTING);
                }
            }
        }
    }

    private static JasperReport compile(File jrxml) throws JRException {
        String jasper = jrxml.getAbsolutePath().replaceAll("\\.jrxml$", ".jasper");
        JasperCompileManager.compileReportToFile(jrxml.getAbsolutePath(), jasper);
        return (JasperReport) net.sf.jasperreports.engine.util.JRLoader.loadObjectFromFile(jasper);
    }

    /** Wie {@code ReportCompiler.compileAllUnder}: Unterberichte, die nicht übersetzen, überspringen. */
    private static void compileAllUnder(Path root) throws IOException {
        List<Path> jrxmls = new ArrayList<>();
        try (Stream<Path> paths = Files.walk(root)) {
            paths.filter(p -> p.getFileName().toString().endsWith(".jrxml")).forEach(jrxmls::add);
        }
        for (Path p : jrxmls) {
            try {
                compile(p.toFile());
            } catch (JRException e) {
                System.err.println("Unterbericht übersprungen: " + p.getFileName() + ": " + e.getMessage());
            }
        }
    }

    /** Wie {@code ReportProcessor.convertParameterTypes}. */
    private static void convertParameterTypes(Map<String, Object> parameters, JasperReport report) {
        Map<String, Class<?>> declared = new HashMap<>();
        for (JRParameter rp : report.getParameters()) {
            declared.put(rp.getName(), rp.getValueClass());
        }
        for (Map.Entry<String, Object> e : parameters.entrySet()) {
            if (!(e.getValue() instanceof String value)) {
                continue;
            }
            Class<?> type = declared.get(e.getKey());
            if (type == null || type == String.class) {
                continue;
            }
            Object converted = convertValue(value, type);
            if (converted != null) {
                e.setValue(converted);
            }
        }
    }

    private static Object convertValue(String value, Class<?> type) {
        if (value == null || value.isEmpty()) {
            return null;
        }
        if (type == Integer.class) {
            return Integer.valueOf(value);
        }
        if (type == Long.class) {
            return Long.valueOf(value);
        }
        if (type == Double.class) {
            return Double.valueOf(value);
        }
        if (type == Float.class) {
            return Float.valueOf(value);
        }
        if (type == Short.class) {
            return Short.valueOf(value);
        }
        if (type == Boolean.class) {
            return Boolean.valueOf(value);
        }
        if (type == BigDecimal.class) {
            return new BigDecimal(value);
        }
        if (type == java.util.Date.class) {
            for (String fmt : List.of("yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd",
                    "dd.MM.yyyy", "dd/MM/yyyy")) {
                try {
                    SimpleDateFormat sdf = new SimpleDateFormat(fmt);
                    sdf.setLenient(false);
                    return sdf.parse(value);
                } catch (ParseException ignored) {
                    // nächstes Format
                }
            }
            throw new IllegalArgumentException("Datum nicht lesbar: " + value);
        }
        return null;
    }

    /** Wie {@code ReportProcessor.exportPdf}: getaggt, Sprache, Titel. */
    private static void exportPdf(JasperPrint print, Locale locale, OutputStream out) throws JRException {
        JRPdfExporter exporter = new JRPdfExporter();
        exporter.setExporterInput(new SimpleExporterInput(print));
        exporter.setExporterOutput(new SimpleOutputStreamExporterOutput(out));
        SimplePdfExporterConfiguration config = new SimplePdfExporterConfiguration();
        config.setTagged(true);
        config.setTagLanguage(locale.toLanguageTag());
        String title = print.getName();
        if (title != null && !title.isBlank()) {
            config.setMetadataTitle(title);
            config.setDisplayMetadataTitle(true);
        }
        exporter.setConfiguration(config);
        exporter.exportReport();
    }

    private static void deleteRecursively(Path dir) throws IOException {
        if (!Files.exists(dir)) {
            return;
        }
        try (Stream<Path> paths = Files.walk(dir)) {
            for (Path p : paths.sorted((a, b) -> b.compareTo(a)).toList()) {
                Files.deleteIfExists(p);
            }
        }
    }
}
