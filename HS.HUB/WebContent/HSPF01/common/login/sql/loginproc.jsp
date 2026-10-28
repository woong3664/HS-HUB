<%@page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="javax.crypto.EncryptedPrivateKeyInfo"%>
<%@page import="java.security.MessageDigest"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONObject"%>
<%@page import="java.sql.*"%>
<%@page import="java.util.Enumeration"%>
<%@page import="java.util.Map"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>
<%@page import="java.util.regex.Matcher"%>
<%@page import="java.util.regex.Pattern"%>

<%@page import="java.security.KeyPairGenerator"%>
<%@page import="java.security.PrivateKey"%>
<%@page import="java.security.PublicKey"%>
<%@page import="java.security.spec.RSAPublicKeySpec"%>
<%@page import="javax.crypto.Cipher"%>

<%@ page import="java.util.Properties"%>
<%@ page import="javax.mail.Message"%>
<%@ page import="javax.mail.Session"%>
<%@ page import="javax.mail.Transport"%>
<%@ page import="javax.mail.internet.InternetAddress"%>
<%@ page import="javax.mail.internet.MimeMessage"%>
<%@ page import="javax.mail.internet.MimeBodyPart"%>
<%@ page import="javax.mail.internet.MimeMultipart"%>
<%@ page import="javax.mail.BodyPart"%>
<%@ page import="javax.mail.Multipart"%>

<%!private String decryptRsa(PrivateKey privateKey, String securedValue) throws Exception
	{
		//  System.out.println("will decrypt : " + securedValue);
		Cipher cipher = Cipher.getInstance("RSA");
		byte[] encryptedBytes = hexToByteArray(securedValue);
		cipher.init(Cipher.DECRYPT_MODE, privateKey);
		byte[] decryptedBytes = cipher.doFinal(encryptedBytes);
		String decryptedValue = new String(decryptedBytes, "utf-8"); // 문자 인코딩 주의.
		return decryptedValue;
	}

	public static byte[] hexToByteArray(String hex)
	{
		if (hex == null || hex.length() % 2 != 0) { return new byte[] {}; }

		byte[] bytes = new byte[hex.length() / 2];
		for (int i = 0; i < hex.length(); i += 2) {
			byte value = (byte) Integer.parseInt(hex.substring(i, i + 2), 16);
			bytes[(int) Math.floor(i / 2)] = value;
		}
		return bytes;
	}%>

<%
	request.setCharacterEncoding("utf-8");
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	ResultSet rs = null;
	CallableStatement cs = null;

	String strCompId = request.getParameter("comp_id");
	String strId = request.getParameter("user_id");
	String strRole = request.getParameter("role_cd");

	//RSA 복호화 부분 추가 20200529김장운
	// 	HttpSession session = request.getSession();
	PrivateKey privateKey = (PrivateKey) session.getAttribute("_HSPF_RSA_WEB_Key_");

	//     System.out.println("------미트숍 도메인 로그인 에러 확인을 위한 로그------");
	//    	System.out.println("privateKey : " + privateKey);
	//    	System.out.println("id : " + strId);
	//    	System.out.println("password : " + request.getParameter("password"));
	//     System.out.println("------미트숍 도메인 로그인 에러 확인을 위한 로그------");

	String password = "";
	password = decryptRsa(privateKey, request.getParameter("password"));

	String strpassword = password.toUpperCase();
	String strpassword_Enc = password;
	String retval = "0";
System.out.println(strpassword_Enc);


	String ip = null;

	ip = request.getHeader("X-Forwarded-For");
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getHeader("Proxy-Client-IP");
	}
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getHeader("WL-Proxy-Client-IP");
	}
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getHeader("HTTP_CLIENT_IP");
	}
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getHeader("HTTP_X_FORWARDED_FOR");
	}
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getHeader("X-Real-IP");
	}
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getHeader("X-RealIP");
	}
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getHeader("REMOTE_ADDR");
	}
	if (ip == null || ip.length() == 0 || "unknown".equalsIgnoreCase(ip)) {
		ip = request.getRemoteAddr();
	}

	try {

		MessageDigest md = MessageDigest.getInstance("SHA-256");
		md.update(strpassword.getBytes());
		byte byteData[] = md.digest();
		StringBuffer sb = new StringBuffer();
		for (int i = 0; i < byteData.length; i++) {
			sb.append(Integer.toString((byteData[i] & 0xff) + 0x100, 16).substring(1));
		}
		StringBuffer hexString = new StringBuffer();
		for (int i = 0; i < byteData.length; i++) {
			String hex = Integer.toHexString(0xff & byteData[i]);
			if (hex.length() == 1) {
				hexString.append('0');
			}
			hexString.append(hex);
		}
		strpassword_Enc = hexString.toString();

		final Pattern SpecialChars = Pattern.compile("['`\"\\-#()@;=*/+!$%~]");
		strId = SpecialChars.matcher(strId).replaceAll("Z"); // 특수문자를 Z로 대체하여 비정상적인 입력은 걸러낼수있게. 20180629 김장운.

		String strSql = "";
		strSql += " SELECT COUNT(*) CNT ";
		strSql += " FROM   Z_USR_INFO_HSPF A ";
		strSql += " WHERE  UPPER(A.USR_ID) ='" + strId.toUpperCase() + "' ";
		strSql += " AND    A.PASSWORD      ='" + strpassword_Enc + "' ";
		strSql += " AND    UPPER(A.COMP_ID)='" + strCompId.toUpperCase() + "'";
		strSql += " AND    USE_YN = 'Y'";


		rs = stmt.executeQuery(strSql);
System.out.println(strSql);


		while (rs.next()) {
			retval = rs.getString("CNT");
		}

		if (retval.equals("1")) {
			String usrNm = "";

			if (ip.indexOf("123.142.124") < 0) {
				/* ALTMT권한 이메일인증 체크 */
				strSql = "";
				strSql += " SELECT A.ROLE_CD, A.USR_NM, CASE WHEN A.ROLE_CD='ALTMT' THEN CASE WHEN B.USE_YN='Y' THEN '1' ELSE 'IP_CHECK' END ELSE '1' END CHK ";
				strSql += " FROM   Z_USR_INFO_HSPF A LEFT OUTER JOIN Z_USR_IP_INFO B ";
				strSql += " ON     A.COMP_ID=B.COMP_ID AND A.USR_ID=B.USR_ID AND B.IP_INFO='" + ip + "' ";
				strSql += " WHERE  UPPER(A.USR_ID) ='" + strId.toUpperCase() + "' ";
				strSql += " AND    UPPER(A.COMP_ID)='" + strCompId.toUpperCase() + "' ";
				strSql += " AND    A.USE_YN = 'Y'";

				rs = stmt.executeQuery(strSql);
				while (rs.next()) {
					strRole = rs.getString("ROLE_CD");
					usrNm = rs.getString("USR_NM");
					retval = rs.getString("CHK");
				}
			}

			if (retval.equals("IP_CHECK")) {
				// 메일전송
				String host = "smtp.office365.com";
				int port = 587;
				final String e_username = "rpa@hsnetw.com";
				final String e_password = "ghktmd10$*";
				String approv_id = "woong3664@hsnetw.com";

				//if (strRole.equals("ALTMT")) approv_id = "kmj@hsnetw.com"; // 강명진
				if (strRole.equals("ALTMT")) approv_id = "lsh@hsnetw.com"; // 강명진 -> 이송훈
				

				String urlInfo = "http://123.142.124.160:8080/HSPF01/export/Z_USR_IP_INFO.jsp";
				// 				String urlInfo = "http://123.142.124.168:19180/HSPF01/export/Z_USR_IP_INFO.jsp"; //Local
				urlInfo = urlInfo + "?V_TYPE=I&V_USR_ID=" + strId.toUpperCase() + "&V_IP_INFO=" + ip + "&V_APPROV_ID=" + approv_id;

				Properties props = System.getProperties();
				props.put("mail.smtp.host", host);
				props.put("mail.smtp.port", port);
				props.put("mail.smtp.auth", "true");
				props.put("mail.smtp.ssl.enable", "false");
				props.put("mail.smtp.ssl.trust", host);
				props.put("mail.smtp.starttls.enable", "true"); //MS365

				Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
					String	id	= e_username;
					String	pw	= e_password;

					protected javax.mail.PasswordAuthentication getPasswordAuthentication()
					{
						return new javax.mail.PasswordAuthentication(id, pw);
					}
				});

				MimeMessage message = new MimeMessage(session2);
				message.setFrom(new InternetAddress(e_username));
				message.setRecipient(Message.RecipientType.TO, new InternetAddress(approv_id));
				message.setSubject("화승HUB 로그인 승인요청");
				String htmlStr = "<br><h3>요청자: " + strId.toUpperCase() + " (" + usrNm + ")</h3><br>" + "<h3>IP주소: " + ip + ")</h3><br>" + "<p>승인 버튼을 누르시면 로그인을 허용할 수 있습니다 : " + "<a href='" + urlInfo + "'>승인</a></p>";

				message.setText(htmlStr, "UTF-8", "html");
				Transport.send(message);

				cs = conn.prepareCall("call USP_Z_LOG_INS(?,?,?,?,?,?)");
				cs.setString(1, strCompId); //V_COMP_ID 			
				cs.setString(2, "L"); //V_TYPE 				
				cs.setString(3, ip); // 			
				cs.setString(4, ""); // 			
				cs.setString(5, strId); // 			
				cs.setString(6, "LOGIN_CHECK"); // 	
				cs.executeQuery();

			} else {
				/*세션생성*/
				session.setAttribute("comp_id", strCompId);
				session.setAttribute("user_id", strId);

				cs = conn.prepareCall("call USP_Z_LOG_INS(?,?,?,?,?,?)");
				cs.setString(1, strCompId); //V_COMP_ID 			
				cs.setString(2, "L"); //V_TYPE 				
				cs.setString(3, ip); // 			
				cs.setString(4, ""); // 			
				cs.setString(5, strId); // 			
				cs.setString(6, "LOGIN"); // 	
				cs.executeQuery();
			}
		} else {
			cs = conn.prepareCall("call USP_Z_LOG_INS(?,?,?,?,?,?)");
			cs.setString(1, strCompId); //V_COMP_ID 			
			cs.setString(2, "L_FAIL"); //V_TYPE 				
			cs.setString(3, ip); // 			
			cs.setString(4, ""); // 			
			cs.setString(5, strId); // 			
			cs.setString(6, "LOGIN"); // 	
			cs.executeQuery();
		}

		subObject = new JSONObject();

		subObject.put("cnt", retval);
		jsonArray.add(subObject);
		jsonObject.put("success", true);
		jsonObject.put("resultList", jsonArray);

		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(jsonObject);
		pw.flush();
		pw.close();

	} catch (Exception e) {
		e.printStackTrace();
		//throw new RuntimeException();
	} finally {
		if (cs != null) try {
			cs.close();
		} catch (SQLException ex) {}
		if (rs != null) try {
			rs.close();
		} catch (SQLException ex) {}
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
	}
%>

