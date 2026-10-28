<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="javax.mail.internet.MimeUtility"%>
<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="java.net.URLDecoder"%>
<%@page import="java.util.HashMap"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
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

<%@ page import="java.io.BufferedReader"%>
<%@ page import="java.io.InputStreamReader"%>
<%@ page import="java.net.HttpURLConnection"%>
<%@ page import="java.net.URL"%>
<%@ page import="java.net.URLEncoder"%>

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.io.*"%>
<%@ page import="org.apache.commons.fileupload.FileItem"%>
<%@ page import="com.hsnetw.util.AES256Util"%>
<%@ page import="java.nio.file.LinkOption"%>

<%@ page import="java.util.regex.Matcher"%>
<%@ page import="java.util.regex.Pattern"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	CallableStatement cs2 = null;
	CallableStatement cs3 = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_REC_NO = request.getParameter("V_REC_NO") == null ? "" : request.getParameter("V_REC_NO");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_SL_CD = request.getParameter("V_SL_CD") == null ? "" : request.getParameter("V_SL_CD");
		
		//V_MAIN_SERVER_YN = "N";

		if (V_TYPE.equals("I")) {
			String[] V_REC_NO_ARR = V_REC_NO.split(",");
			
			String V_EMAIL = "";
			String V_EMAIL_CC = "";
			
			if (V_SL_CD.equals("A101")) {
				V_EMAIL = "sbm616@hsnetw.com,cjw138@hsnetw.com";
				V_EMAIL_CC = "bjg@hsnetw.com,yjw@hsnetw.com";
			} else if (V_SL_CD.equals("E101")) {
				V_EMAIL = "sbm616@hsnetw.com,bjg@hsnetw.com,msk@hsnetw.com";
			}
			else {
				V_EMAIL = "bjg@hsnetw.com,msk@hsnetw.com";
				V_EMAIL_CC = "yjw@hsnetw.com";
			}
			
			if(V_MAIN_SERVER_YN.equals("N")) {
				V_EMAIL = "yjw@hsnetw.com";
				V_EMAIL_CC = "";
			}
			
			String[] V_EMAIL_ARR = V_EMAIL.split(",");
			InternetAddress[] toAddr = new InternetAddress[V_EMAIL_ARR.length];
			
			boolean err = false; 
			for(int i = 0 ; i < V_EMAIL_ARR.length ; i ++){
				//올바른 메일 주소 형식인지 체크
				String regex = "^[_a-z0-9-]+(.[_a-z0-9-]+)*@(?:\\w+\\.)+\\w+$"; 
				Pattern p = Pattern.compile(regex); 
				Matcher m = p.matcher(V_EMAIL_ARR[i]); 
				if(m.matches()) { 
					err = true; 
					toAddr[i] = new InternetAddress (V_EMAIL_ARR[i]);
				}
			}
			
			if(err){
				long time = System.currentTimeMillis();
				SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
				SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
				String today = dayTime.format(new Date(time));
				String now = dayTime2.format(new Date(time));

				boolean skip = false;
				String client = "";

				String subject = "[화승네트웍스] 샘플 입고 알림";
				if(V_MAIN_SERVER_YN.equals("N")) {
					subject = "테스트 메일입니다. 실제X, 메일 내용 형식만 확인요망" ;
				}
				String body = "";

				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) 에 접속하시어 하기 샘플 입고예정건 확인 바랍니다.</SPAN>";
				body += "<br>";
				
				body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div><br><br>";
				body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\" width=\"120\">요청자</td><td class=\"td_hd_text\" width=\"150\">공급사</td><td class=\"td_hd_text\" width=\"150\">품목명</td><td class=\"td_hd_text\" width=\"150\">납기요청일</td><td class=\"td_hd_text\" width=\"120\">수량</td></tr>";
				
				for (int i = 0; i < V_REC_NO_ARR.length; i++) {
					String sql = ""; 
					sql += " SELECT REC_USR_NM, BP_CD, ITEM_NM, TO_CHAR(DUE_DT, 'YYYY-MM-DD') DUE_DT, SAMPLE_AMOUNT "; 
					sql += " FROM V_ALTMT_SAMPLE_HSPF ";
					sql += " WHERE REC_NO = '" + V_REC_NO_ARR[i] + "' "; 
					sql += " AND COMP_ID = '" + V_COMP_ID + "' ";
					rs = stmt.executeQuery(sql);
					
					if (rs.next()) {
						String V_SAMPLE_AMOUNT = formatSampleAmount(rs.getString("SAMPLE_AMOUNT"));
						String V_NOT_NULL_BP_CD = (rs.getString("BP_CD") == null || rs.getString("BP_CD").equals("null")) ? "" : rs.getString("BP_CD");
						body += "<tr><td class=\"td_hd_text\">" + rs.getString("REC_USR_NM") + "</td><td class=\"td_hd_text\">" + V_NOT_NULL_BP_CD + "</td><td class=\"td_hd_text\">" + rs.getString("ITEM_NM") + "</td><td class=\"td_hd_text\">" + rs.getString("DUE_DT") + "</td><td class=\"td_hd_text\">" + V_SAMPLE_AMOUNT + "</td></tr>";
					}
				}
				body += "</table><br><br>";
				body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444 ; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div>";
				if(V_MAIN_SERVER_YN.equals("N")) {
					body += "<span style='color:blue'>TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.TEST테스트메일입니다.</span>";
				}
				body += "<span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
				
				//아웃룩
				String host = "smtp.office365.com";
				int port = 587;

				final String username = "rpa@hsnetw.com";
				final String password = "ghktmd10$*";

				Properties props = System.getProperties();
				props.put("mail.smtp.host", host);
				props.put("mail.smtp.port", port);
				props.put("mail.smtp.auth", "true");
//	 			props.put("mail.smtp.ssl.enable", "false");
				props.put("mail.smtp.ssl.trust", host);
				props.put("mail.smtp.starttls.enable", "true");

				String recipient = V_EMAIL;
				
				//Session 생성 
				Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
					String	un	= username;
					String	pw	= password;

					protected javax.mail.PasswordAuthentication getPasswordAuthentication()
					{
						return new javax.mail.PasswordAuthentication(un, pw);
					}
				});
				session2.setDebug(false); //for debug

				Message mimeMessage = new MimeMessage(session2); //MimeMessage 생성 
				mimeMessage.setFrom(new InternetAddress("rpa@hsnetw.com"));
//	 			mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
				mimeMessage.setRecipients(Message.RecipientType.TO, toAddr);
				
				if (!V_EMAIL_CC.trim().equals("")) {
					String[] ccList = V_EMAIL_CC.split(",");
					
					InternetAddress[] ccAddress = new InternetAddress[ccList.length];
					int count = 0;
					for (String cc : ccList) {
						ccAddress[count] = new InternetAddress(cc.trim());
						count++;
					}
					mimeMessage.setRecipients(Message.RecipientType.CC, ccAddress);
				}
				
				BodyPart messageBodyPart = new MimeBodyPart();
				messageBodyPart.setContent(body, "text/html;charset=UTF-8");

				Multipart multipart = new MimeMultipart();
				multipart.addBodyPart(messageBodyPart);

//		 		mimeMessage.setSubject(subject); //제목셋팅 
				mimeMessage.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B")); //제목셋팅 
				mimeMessage.setContent(multipart);
				Transport.send(mimeMessage); //javax.mail.Transport.send() 이용
				
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("메일 전송이 완료되었습니다.");
				pw.flush();
				pw.close();
			}
			else{
				response.setContentType("text/plain; charset=UTF-8");
				PrintWriter pw = response.getWriter();
				pw.print("부적절한 이메일입니다. 이메일 주소를 확인해주세요.");
				pw.flush();
				pw.close();
			}

		}
	} catch (Exception e) {
		response.setContentType("text/plain; charset=UTF-8");
		PrintWriter pw = response.getWriter();
		pw.print(e.toString());
		pw.flush();
		pw.close();

		e.printStackTrace();
	} finally {
		if (cs != null) try {
			cs.close();
		} catch (SQLException ex) {}
		if (cs2 != null) try {
			cs2.close();
		} catch (SQLException ex) {}
		if (cs3 != null) try {
			cs3.close();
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

<%!
public static String formatSampleAmount(String raw) {
    if (raw == null || raw.trim().isEmpty()) {
        return "";
    }

    // 연속된 숫자(소수점이나 콤마 포함)를 찾는 패턴
    Pattern numberPattern = Pattern.compile("([-+]?[0-9]+(?:[.,][0-9]+)?)");
    Matcher m = numberPattern.matcher(raw);
    StringBuffer out = new StringBuffer();

    while (m.find()) {
        String numToken = m.group(1).replace(",", ""); // 내부 콤마 제거
        double value = Double.parseDouble(numToken);
        String formatted = String.format("%,.0f", value); // 천단위 콤마, 소수점 이하 0자리
        m.appendReplacement(out, formatted);
    }
    m.appendTail(out);
    return out.toString();
}
%>


