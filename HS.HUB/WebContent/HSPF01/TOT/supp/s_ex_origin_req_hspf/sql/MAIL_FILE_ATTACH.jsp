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
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_BP_NM = request.getParameter("V_BP_NM") == null ? "" : request.getParameter("V_BP_NM");
		String V_CP_NO = request.getParameter("V_CP_NO") == null ? "" : request.getParameter("V_CP_NO");
		String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR") == null ? "" : request.getParameter("V_MAIL_ADDR");
		String V_MAIL_CC = request.getParameter("V_MAIL_CC") == null ? "" : request.getParameter("V_MAIL_CC");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
		String V_MAIL_CONTENT1 = request.getParameter("V_MAIL_CONTENT1") == null ? "" : request.getParameter("V_MAIL_CONTENT1");
		String V_MAIL_CONTENT2 = request.getParameter("V_MAIL_CONTENT2") == null ? "" : request.getParameter("V_MAIL_CONTENT2");
		String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE");

		//V_MAIN_SERVER_YN = "N";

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
			props.put("mail.smtp.ssl.protocols", "TLSv1.2");

			Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
				String	id	= username;
				String	pw	= password;

				protected javax.mail.PasswordAuthentication getPasswordAuthentication()
				{
					return new javax.mail.PasswordAuthentication(id, pw);
				}
			});
			String subject = V_MAIL_TITLE;
			String body = "";

			//String body = V_MAIL_CONTENT1 + V_MAIL_CONTENT2;
			String V_ITEM_CD = "";
			String V_BP_ITEM_CD = "";
			String V_ITEM_NM = "";

			body = "";

			cs = conn.prepareCall("call USP_S_EX_ORIGIN_REQ_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, "MS");//V_TYPE
			cs.setString(3, "");//V_YYYY
			cs.setString(4, "");//V_BP_CD
			cs.setString(5, "");//V_BP_NM
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_BP_ITEM_CD
			cs.setString(8, "");//V_ITEM_NM
			cs.setString(9, V_CP_NO);//V_CP_NO
			cs.setString(10, "");//V_SEQ
			cs.setString(11, "");//V_FILE_NAME
			cs.setString(12, "");//V_FILE_IN_SYSTEM_NM
			cs.setString(13, "");//V_MAIL
			cs.setString(14, "");//V_MAIL_CC
			cs.setString(15, "");//V_PARAM1
			cs.setString(16, "");//V_PARAM2
			cs.setString(17, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(18);
			int k = 0;
			while (rs.next()) {
				V_ITEM_CD = rs.getString("ITEM_CD") == null ? "" : rs.getString("ITEM_CD");
				V_BP_ITEM_CD = rs.getString("BP_ITEM_CD") == null ? "" : rs.getString("BP_ITEM_CD");
				V_ITEM_NM = rs.getString("ITEM_NM") == null ? "" : rs.getString("ITEM_NM");

				if (k == 0) {
					body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div><span>" + V_MAIL_CONTENT1 + " </span><br><br>";
					body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\" width=\"150\">품목코드</td><td class=\"td_hd_text\" width=\"150\">해외법인 품목코드</td><td class=\"td_hd_text\" width=\"150\">품명</td></tr>";
				}
				body += "<tr><td class=\"td_hd_text\">" + V_ITEM_CD + "</td><td class=\"td_hd_text\">" + V_BP_ITEM_CD + "</td><td class=\"td_hd_text\">" + V_ITEM_NM + "</td></tr>";
				k++;
			}

			body += "</table><br><br>";
			body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444 ; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div><span>" + V_MAIL_CONTENT2 + " </span><br><br>";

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

			message.setContent(mp);
			Transport.send(message);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("메일 전송이 완료되었습니다.");
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("ADDR")) {
			String sql = "";
			sql += " SELECT NVL(A.BP_NAME, B.BP_NM) BP_NAME, A.BP_EMAIL FROM B_H_BP_MAIL_ADDR A ";
			sql += " LEFT OUTER JOIN B_BIZ_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID AND A.BP_CD = B.BP_CD ";
			sql += " WHERE A.BP_CD = '" + V_BP_CD + "' AND A.COMP_ID = '" + V_COMP_ID + "' AND A.SEND_TYPE = 'TO' AND A.USER_ID='" + V_USR_ID + "'";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("BP_EMAIL"));
				subObject.put("DTL_NM", rs.getString("BP_NAME"));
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
			sql += " SELECT NVL(A.BP_NAME, B.BP_NM) BP_NAME, A.BP_EMAIL FROM B_H_BP_MAIL_ADDR A ";
			sql += " LEFT OUTER JOIN B_BIZ_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID AND A.BP_CD = B.BP_CD ";
			sql += " WHERE A.BP_CD = '" + V_BP_CD + "' AND A.COMP_ID = '" + V_COMP_ID + "' AND A.SEND_TYPE = 'CC' AND A.USER_ID='" + V_USR_ID + "'";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("BP_EMAIL"));
				subObject.put("DTL_NM", rs.getString("BP_NAME"));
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


