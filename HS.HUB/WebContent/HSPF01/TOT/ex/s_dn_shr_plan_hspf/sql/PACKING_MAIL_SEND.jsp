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
		if (V_TYPE.equals("SEND")) {
			String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
			String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
			String V_ATTACH_CONTENT = request.getParameter("V_ATTACH_CONTENT") == null ? "" : request.getParameter("V_ATTACH_CONTENT");
			String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR") == null ? "" : request.getParameter("V_MAIL_ADDR");
			String V_MAIL_CC = request.getParameter("v_MAIL_CC") == null ? "" : request.getParameter("v_MAIL_CC");
			
			//Html 파일 만들기 시작
			
            String filePath = "email-content.html";
            try (BufferedWriter writer = new BufferedWriter(new FileWriter(filePath))) {
                writer.write(V_ATTACH_CONTENT);
            } catch (IOException e) {
                e.printStackTrace();
                return;
            }
			
			//Html 파일 만들기 종료	
			
			AES256Util aesUtil = new AES256Util();
			String sql = "";
			sql += " SELECT EMAIL, EMAIL_PASSWORD ";
			sql += " FROM Z_USR_INFO_HSPF";
			sql += " WHERE USR_ID =?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, V_USR_ID);
			rs = pstmt.executeQuery();

			String rsPassword = "";
			String V_MAIL_FROM = "";
			if (rs.next()) {
				V_MAIL_FROM = rs.getString("EMAIL");
				rsPassword = rs.getString("EMAIL_PASSWORD");
			}
             
			//MS365
			String host = "smtp.office365.com";
			int port = 587;

			final String username = V_MAIL_FROM;
			final String password = aesUtil.decrypt(rsPassword);

			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
			props.put("mail.smtp.ssl.enable", "false");
			props.put("mail.smtp.ssl.trust", host);
			props.put("mail.smtp.starttls.enable", "true"); //MS365
			
            Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
				String	id	= username;
				String	pw	= password;
				
				protected javax.mail.PasswordAuthentication getPasswordAuthentication()
				{
					return new javax.mail.PasswordAuthentication(id, pw);
				}
			});
			String subject = V_MAIL_TITLE;
			String body = V_MAIL_CONTENT;

			MimeMessage message = new MimeMessage(session2);
			message.setFrom(new InternetAddress(V_MAIL_FROM));

			String[] recipientList = V_MAIL_ADDR.split(",");
			InternetAddress[] recipientAddress = new InternetAddress[recipientList.length];
			int count = 0;
			for (String recipient : recipientList) {
				recipientAddress[count] = new InternetAddress(recipient.trim());
				count++;
			}
			message.setRecipients(Message.RecipientType.TO, recipientAddress);

			if (!V_MAIL_CC.trim().equals("")) {
				String[] ccList = V_MAIL_CC.split(",");
				InternetAddress[] ccAddress = new InternetAddress[ccList.length];
				count = 0;
				for (String cc : ccList) {
					ccAddress[count] = new InternetAddress(cc.trim());
					count++;
				}
				message.setRecipients(Message.RecipientType.CC, ccAddress);
			}

			InternetAddress[] bccMailAddr = { new InternetAddress(V_MAIL_FROM) };
			message.setRecipients(Message.RecipientType.BCC, bccMailAddr);

			message.setSubject(subject);

			BodyPart mbp1 = new MimeBodyPart();
			mbp1.setContent(body, "text/html;charset=UTF-8");

			message.setSubject(MimeUtility.encodeText(subject, "euc-kr", "B"));
			Multipart mp = new MimeMultipart();

            MimeBodyPart attachmentPart = new MimeBodyPart();
            FileDataSource source = new FileDataSource(filePath);
            attachmentPart.setDataHandler(new DataHandler(source));
            attachmentPart.setFileName(V_MAIL_TITLE + ".html");
            
            
			mp.addBodyPart(mbp1);
			mp.addBodyPart(attachmentPart);

			message.setContent(mp);
			Transport.send(message);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("메일 전송이 완료되었습니다.");
			pw.flush();
			pw.close();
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


