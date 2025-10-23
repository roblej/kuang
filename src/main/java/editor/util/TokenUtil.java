package editor.util;

import java.nio.charset.StandardCharsets; // 문자열 → 바이트 변환 시 UTF-8 인코딩 사용
import java.security.MessageDigest;       // SHA-256 등 해시 알고리즘 제공
import java.security.SecureRandom;        // 보안 강도가 높은 난수 생성기
import java.util.Base64;                  // 바이트 배열 ↔ Base64 인코딩/디코딩

/**
 * TokenUtil 클래스
 * - 보안 관련 토큰을 생성하거나 문자열을 SHA-256 해시로 변환하는 유틸리티
 * - 주로 비밀번호 재설정, 이메일 인증, 세션 관리 등에 사용
 */
public final class TokenUtil {
    // 단일 인스턴스로 재사용되는 보안 난수 생성기
    private static final SecureRandom rnd = new SecureRandom();

    /**
     * generateRawToken()
     * - 이메일 인증/비밀번호 재설정 등에 사용할 **원본 토큰**을 생성
     * - 256비트(32바이트) 랜덤 바이트 → URL-safe Base64 문자열로 인코딩
     * - Base64 padding(=) 제거하여 URL에 안전하게 삽입 가능
     *
     * @return 랜덤 토큰 문자열 (예: "aBcD...ZyXw")
     */
    public static String generateRawToken() {
        byte[] buf = new byte[32];       // 256비트 = 32바이트 크기의 배열
        rnd.nextBytes(buf);              // 보안 난수 생성기로 배열 채우기
        return Base64.getUrlEncoder()
                .withoutPadding()   // URL에 안전하도록 padding '=' 제거
                .encodeToString(buf);
    }

    /**
     * sha256()
     * - 주어진 문자열을 SHA-256 알고리즘으로 해시 후, **소문자 hex 문자열**로 반환
     * - 비밀번호 검증, 토큰 비교 등 해시 기반 보안 검증에 활용
     *
     * 처리 과정:
     *  1) 문자열 → UTF-8 바이트 배열
     *  2) SHA-256 해시 → 32바이트 다이제스트
     *  3) 각 바이트를 2자리 16진수(hex)로 변환 → 총 64자리 문자열
     *
     * @param s 해싱할 원본 문자열
     * @return 64자리 소문자 hex 문자열
     */
    public static String sha256(String s) {
        try {
            MessageDigest md = MessageDigest.getInstance("SHA-256"); // SHA-256 해시 객체 생성
            byte[] dig = md.digest(s.getBytes(StandardCharsets.UTF_8)); // 입력값 해시
            StringBuilder sb = new StringBuilder(64); // 결과 저장 (16진수 64자)
            for (byte b : dig) {
                sb.append(String.format("%02x", b)); // 바이트 → 2자리 16진수(hex)
            }
            return sb.toString();
        } catch (Exception e) {
            // SHA-256 알고리즘을 지원하지 않는 경우(거의 없음)
            throw new RuntimeException(e);
        }
    }
}