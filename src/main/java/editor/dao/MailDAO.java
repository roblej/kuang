package editor.dao;

import jakarta.mail.*;
import editor.util.SimpleEnvLoader;
import jakarta.mail.internet.InternetAddress;
import jakarta.mail.internet.MimeMessage;

import java.util.Properties;

public class MailDAO {

    private static final String SMTP_HOST = "smtp.gmail.com"; //Gmail은 smtp.gmail.com
    private static final String SMTP_PORT = "587";
    private static final String SENDER_EMAIL = SimpleEnvLoader.getEnv("MAIL_USER"); // 보내는 사람 이메일 주소
    private static final String SENDER_PASSWORD = SimpleEnvLoader.getEnv("MAIL_PASS"); // 보내는 사람 비밀번호

    public static void sendMail(String toEmail, String subject, String content) throws MessagingException {
        // 1. 메일 세션 설정을 위한 Properties 객체 생성
        Properties props = new Properties();
        props.put("mail.smtp.host", SMTP_HOST); // SMTP 서버 호스트 설정
        props.put("mail.smtp.port", SMTP_PORT); // SMTP 서버 포트 설정
        props.put("mail.smtp.auth", "true"); // SMTP 인증 사용 설정
        props.put("mail.smtp.starttls.enable", "true"); // TLS 암호화 사용 설정 (보안 연결)
        props.put("mail.smtp.ssl.protocols", "TLSv1.2"); // 특정 환경에서 SSL/TLS 버전 문제 발생 시 추가 (권장)

        // 2. 인증 정보를 담는 Authenticator 객체 생성
        // SENDER_EMAIL과 SENDER_PASSWORD를 사용하여 SMTP 서버에 인증합니다.
        Authenticator auth = new Authenticator() {
            protected PasswordAuthentication getPasswordAuthentication() {
                return new PasswordAuthentication(SENDER_EMAIL, SENDER_PASSWORD);
            }
        };

        // 3. Session 객체 생성 (인증 정보를 포함한 메일 세션)
        // Session.getInstance() 메서드를 사용하여 메일 세션 인스턴스를 가져옵니다.
        Session session = Session.getInstance(props, auth);
        session.setDebug(true); // 디버그 모드 활성화 (콘솔에 메일 전송 과정 출력)

        try {
            // 4. MimeMessage 객체 생성 (실제 이메일 메시지 구성)
            MimeMessage message = new MimeMessage(session);

            // 보내는 사람 이메일 주소 설정
            // InternetAddress는 이메일 주소를 나타내는 클래스입니다.
            message.setFrom(new InternetAddress(SENDER_EMAIL));

            // 받는 사람 이메일 주소 설정
            // Message.RecipientType.TO는 '받는 사람'을 의미합니다.
            message.addRecipient(Message.RecipientType.TO, new InternetAddress(toEmail));

            // 이메일 제목 설정
            // 제목에 한글이 포함될 경우 깨지지 않도록 "UTF-8" 인코딩을 명시합니다.
            message.setSubject(subject, "UTF-8");

            // 이메일 내용 설정
            // 내용에 한글이 포함될 경우 깨지지 않도록 "UTF-8" 인코딩을 명시합니다.
            // "text/plain"은 일반 텍스트 형식, "text/html"은 HTML 형식으로 보낼 때 사용합니다.
            message.setContent(content, "text/plain;charset=UTF-8");

            // 5. 메일 전송
            // Transport.send() 메서드를 사용하여 구성된 메시지를 SMTP 서버를 통해 전송합니다.
            Transport.send(message);
            System.out.println("이메일 전송 성공: " + toEmail); // 성공 로그 출력

        } catch (MessagingException e) {
            // 이메일 전송 중 예외 발생 시 처리
            System.err.println("이메일 전송 실패: " + e.getMessage()); // 에러 로그 출력
            throw e; // 예외를 다시 던져서 호출하는 곳(SendMailAction)에서 처리할 수 있도록 함
        }
    }
}
