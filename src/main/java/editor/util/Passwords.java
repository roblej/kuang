// editor.util.Passwords (새 파일)
package editor.util;

import org.mindrot.jbcrypt.BCrypt;

// 사용자의 비밀번호를 암호화 시키기 위한 클래스
// 종속성 BCrypt를 사용함

public final class Passwords {
    private Passwords() {}
    public static String hash(String plain) {
        if (plain == null || plain.isEmpty()) throw new IllegalArgumentException("empty password");
        return BCrypt.hashpw(plain, BCrypt.gensalt(12));
    }
}