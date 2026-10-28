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

<%@ page import="org.apache.poi.xssf.usermodel.XSSFWorkbook" %>
<%@ page import="org.apache.poi.xssf.usermodel.XSSFSheet" %>
<%@ page import="org.apache.poi.xssf.usermodel.XSSFRow" %>
<%@ page import="org.apache.poi.xssf.usermodel.XSSFCell" %>
<%@ page import="org.apache.poi.xssf.usermodel.XSSFFont" %>
<%@ page import="org.apache.poi.ss.usermodel.CellStyle" %>
<%@ page import="org.apache.poi.ss.usermodel.BorderStyle" %>
<%@ page import="org.apache.poi.ss.usermodel.FillPatternType" %>
<%@ page import="org.apache.poi.ss.usermodel.HorizontalAlignment" %>
<%@ page import="org.apache.poi.ss.usermodel.VerticalAlignment" %>
<%@ page import="org.apache.poi.ss.usermodel.IndexedColors" %>
<%@ page import="org.apache.poi.ss.util.CellRangeAddress" %>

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
		String V_URL = request.getParameter("V_URL") == null ? "" : request.getParameter("V_URL");
		String V_FILE_NM = request.getParameter("V_FILE_NM") == null ? "" : request.getParameter("V_FILE_NM");
		String V_FILE_IN_SYSTEM_NM = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM");
		String V_CP_NO = request.getParameter("V_CP_NO") == null ? "" : request.getParameter("V_CP_NO");
		String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR") == null ? "" : request.getParameter("V_MAIL_ADDR");
		String V_MAIL_CC = request.getParameter("V_MAIL_CC") == null ? "" : request.getParameter("V_MAIL_CC");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
		String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_2V_YN = request.getParameter("V_2V_YN") == null ? "" : request.getParameter("V_2V_YN");


		if (V_TYPE.equals("SEND_I")) {
			
			AES256Util aesUtil = new AES256Util();
			String sql = "";
			sql += " SELECT EMAIL_PASSWORD ";
			sql += " FROM Z_USR_INFO_HSPF";
			sql += " WHERE USR_ID =? AND EMAIL =?";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, V_USR_ID);
			pstmt.setString(2, V_MAIL_FROM);
			rs = pstmt.executeQuery();

			String rsPassword = "";
			if (rs.next()) {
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
			mp.addBodyPart(mbp1);

			MimeBodyPart mbp2 = new MimeBodyPart();
			//로컬
			//FileDataSource fds = new FileDataSource("D:\\TEST\\" + V_FILE_IN_SYSTEM_NM); //파일 읽어오기
			//서버
			FileDataSource fds = new FileDataSource("/data/S_BILL/" + V_FILE_IN_SYSTEM_NM); //파일 읽어오기
			mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
			// 파일명을 RFC2231(filename*=UTF-8'')로 직접 지정한다.
			// RFC2047 인코딩 워드(=?euc-kr?B?...?=) 방식은 파일명이 길면 여러 워드로 쪼개지고
			// 파라미터 값에서 '?' 구분자가 깨져 수신측(MS365/Outlook)이 디코딩하지 못한다.
			String rfc2231Name = URLEncoder.encode(V_FILE_NM + ".xlsx", "UTF-8").replace("+", "%20").replace("*", "%2A");
			mbp2.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + rfc2231Name);
			mp.addBodyPart(mbp2);

			message.setContent(mp);
			Transport.send(message);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("메일 전송이 완료되었습니다.");
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("ADDR")) {
			String sql = "";
			sql += " SELECT EMP_NAME, EMAIL FROM B_BIZ_EMP_INFO ";
			sql += " WHERE BP_CD = '" + V_BP_CD + "' AND COMP_ID = '" + V_COMP_ID + "' ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("EMAIL"));
				subObject.put("DTL_NM", rs.getString("EMP_NAME"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();
		} else if (V_TYPE.equals("CC")) {
			String sql = "";
			sql += " SELECT EMP_NAME, EMAIL FROM B_BIZ_EMP_INFO ";
			sql += " WHERE BP_CD = '" + V_BP_CD + "' AND COMP_ID = '" + V_COMP_ID + "' ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("EMAIL"));
				subObject.put("DTL_NM", rs.getString("EMP_NAME"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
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


