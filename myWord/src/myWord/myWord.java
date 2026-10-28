package myWord;

import java.text.SimpleDateFormat;
import java.util.Date;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class myWord {
	public static String removeSC(String input)
	{ // 특수문자 제거 메소드
		final Pattern SpecialChars = Pattern.compile("['`\\\"-#()@;=*/+!$%~]");
		String UserInput = SpecialChars.matcher(input).replaceAll("Z"); // 특수문자를
																		// Z로
																		// 변환하여
																		// 이상한
																		// 입력
																		// 방어.
		UserInput.replaceAll(" ", ""); // 공백 제거

		return UserInput;

	}

	public static boolean checkRW(String input)
	{
		final String regex = "(union|select|from|where|drop|update|user_tables|user_table_columns|schema|declare|delete|rownum|insert|substr|ascii)";

		final Pattern pattern = Pattern.compile(regex, Pattern.CASE_INSENSITIVE);
		final Matcher matcher = pattern.matcher(input);

		if (matcher.find()) {
			return true;
		} else {
			return false;
		}
	}

	public static void main(String[] args)
	{
		SimpleDateFormat sdf1 = new SimpleDateFormat("yyMMddHH");        
		Date now = new Date();         
		String nowTime1 = sdf1.format(now);
		System.out.println(nowTime1);
		// String strpassword = "JJW1234";
		// String strpassword_Enc = "";
		// MessageDigest md;
		// try {
		// md = MessageDigest.getInstance("SHA-256");
		// md.update(strpassword.getBytes());
		// byte byteData[] = md.digest();
		// StringBuffer sb = new StringBuffer();
		// for (int i = 0; i < byteData.length; i++) {
		// sb.append(Integer.toString((byteData[i] & 0xff) + 0x100,
		// 16).substring(1));
		// }
		// StringBuffer hexString = new StringBuffer();
		// for (int i = 0; i < byteData.length; i++) {
		// String hex = Integer.toHexString(0xff & byteData[i]);
		// if (hex.length() == 1) {
		// hexString.append('0');
		// }
		// hexString.append(hex);
		// }
		// strpassword_Enc = hexString.toString();
		// System.out.println(strpassword_Enc);
		// } catch (NoSuchAlgorithmException e) {
		// // TODO Auto-generated catch block
		// e.printStackTrace();
		// }
	}
}
