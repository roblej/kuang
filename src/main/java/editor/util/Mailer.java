package editor.util;

import jakarta.mail.*;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;
import java.io.InputStream;
import java.nio.charset.StandardCharsets;
import java.util.Properties;

public final class Mailer {

    private static String USER;        // mail.user (지메일 주소)
    private static String PASS;        // mail.pass (앱 비밀번호)
    private static String FROM_ADDR;   // mail.from (기본 발신 주소)
    private static String FROM_NAME;   // mail.fromName (발신자 표시명)

    private static Session session;

    static {
        try {
            // 1) classpath:/mail.properties 로드 (WEB-INF/classes 또는 src/main/resources)
            Properties conf = new Properties();
            try (InputStream in = Mailer.class.getClassLoader().getResourceAsStream("mail.properties")) {
                if (in != null) conf.load(in);
            }

            // 2) 필수 값 (환경변수로도 덮어쓰기 허용)
            USER = getenvOr(conf, "MAIL_USER", "mail.user", null);
            PASS = getenvOr(conf, "MAIL_PASS", "mail.pass", null);

            if (USER == null || PASS == null) {
                throw new IllegalStateException("메일 계정/앱비밀번호 설정이 없습니다. (mail.user / mail.pass)");
            }

            // 발신자 이름/주소
            FROM_NAME = getenvOr(conf, "MAIL_FROM_NAME", "mail.fromName", "No-Reply");
            FROM_ADDR = conf.getProperty("mail.from", USER); // 지정 안하면 USER와 동일

            // 3) SMTP 옵션들 (properties에서 읽고 기본값 제공)
            String host      = conf.getProperty("mail.smtp.host", "smtp.gmail.com");
            String port      = conf.getProperty("mail.smtp.port", "587");
            String auth      = conf.getProperty("mail.smtp.auth", "true");
            String starttls  = conf.getProperty("mail.smtp.starttls.enable", "true");
            String starttlsR = conf.getProperty("mail.smtp.starttls.required", "true"); // 선택
            String sslEnable = conf.getProperty("mail.smtp.ssl.enable");                // 465 쓰면 true
            String connTo    = conf.getProperty("mail.smtp.connectiontimeout", "10000");
            String readTo    = conf.getProperty("mail.smtp.timeout", "10000");
            String writeTo   = conf.getProperty("mail.smtp.writetimeout", "10000");
            String debug     = conf.getProperty("mail.debug", "false");

            Properties props = new Properties();
            props.put("mail.transport.protocol", "smtp");
            props.put("mail.smtp.host", host);
            props.put("mail.smtp.port", port);
            props.put("mail.smtp.auth", auth);

            // STARTTLS (587) 또는 SSL(465) 중 하나만 켬
            if ("true".equalsIgnoreCase(starttls)) {
                props.put("mail.smtp.starttls.enable", "true");
                props.put("mail.smtp.starttls.required", starttlsR);
            }
            if ("true".equalsIgnoreCase(sslEnable)) {
                props.put("mail.smtp.ssl.enable", "true");
                // SSL 쓰면 보통 포트 465
            }

            // 타임아웃
            props.put("mail.smtp.connectiontimeout", connTo);
            props.put("mail.smtp.timeout", readTo);
            props.put("mail.smtp.writetimeout", writeTo);

            // 디버그
            Session s = Session.getInstance(props, new Authenticator() {
                @Override protected PasswordAuthentication getPasswordAuthentication() {
                    return new PasswordAuthentication(USER, PASS);
                }
            });
            s.setDebug("true".equalsIgnoreCase(debug));
            session = s;

        } catch (Exception e) {
            throw new ExceptionInInitializerError(e);
        }
    }

    private Mailer() {}

    private static String getenvOr(Properties p, String envKey, String propKey, String defVal) {
        String v = SimpleEnvLoader.getEnv(envKey);
        if (v != null && !v.isEmpty()) return v;
        v = p.getProperty(propKey);
        return (v != null && !v.isEmpty()) ? v : defVal;
    }

    /** HTML 본문 발송 */
    public static void send(String to, String subject, String htmlBody) {
        try {
            MimeMessage msg = new MimeMessage(session);
            msg.setFrom(new InternetAddress(FROM_ADDR, FROM_NAME, StandardCharsets.UTF_8.name()));
            msg.setRecipients(Message.RecipientType.TO, InternetAddress.parse(to, false));
            msg.setSubject(subject, StandardCharsets.UTF_8.name());
            msg.setContent(htmlBody, "text/html; charset=UTF-8");
            Transport.send(msg);
        } catch (Exception e) {
            throw new RuntimeException("메일 발송 실패: " + e.getMessage(), e);
        }
    }
}