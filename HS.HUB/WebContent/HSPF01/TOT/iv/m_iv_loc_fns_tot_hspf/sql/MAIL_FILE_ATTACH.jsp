<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="/HSPF01/common/DB_Connection.jsp"%>

<%@ page import="javax.activation.DataHandler"%>
<%@ page import="javax.activation.FileDataSource"%>
<%@ page import="javax.mail.internet.MimeUtility"%>
<%@ page import="org.json.simple.JSONArray"%>
<%@ page import="org.json.simple.JSONValue"%>
<%@ page import="net.sf.json.JSONObject"%>
<%@ page import="java.io.PrintWriter"%>
<%@ page import="java.io.StringWriter"%>
<%@ page import="java.net.URLDecoder"%>
<%@ page import="java.util.HashMap"%>
<%@ page import="org.apache.commons.lang.StringUtils"%>

<%@ page import="java.text.SimpleDateFormat"%>
<%@ page import="java.util.Date"%>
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

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.io.*"%>
<%@ page import="org.apache.commons.fileupload.FileItem"%>

<%@ page import="com.hsnetw.util.AES256Util" %>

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

		String V_COMP_ID = request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE");
		String V_USR_ID = request.getParameter("V_USR_ID");
		String V_BP_CD = request.getParameter("V_BP_CD");
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM").replace("-", "").substring(0, 6);
		
		String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
		String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR");
		String V_MAIL_CC = request.getParameter("V_MAIL_CC");
		String V_MAIL_BCC = request.getParameter("V_MAIL_BCC");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT");
		
		if (V_TYPE.equals("MAIL")) {
// 			String savePath = "/data/ELEC/";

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

			//아웃룩
			String host = "smtp.office365.com";
			int port = 587;
// 			final String username = "rpa@hsnetw.com";
// 			final String password = "ghktmd10$*";
			final String username = V_MAIL_FROM;
			final String password = aesUtil.decrypt(rsPassword);

			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
			props.put("mail.smtp.ssl.enable", "false");
			props.put("mail.smtp.ssl.trust", host);
			props.put("mail.smtp.starttls.enable", "true");

			Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
				String id = username;
				String pw = password;

				protected javax.mail.PasswordAuthentication getPasswordAuthentication() {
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
			    
// 		 		cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
// 		 		cs.setString(1, V_COMP_ID);//V_COMP_ID
// 		 		cs.setString(2, V_TYPE); //V_TYPE
// 		 		cs.setString(3, V_BP_CD);//V_BP_CD
// 		 		cs.setString(4, recipient.trim());//V_BP_EMAIL
// 		 		cs.setString(5, "");//V_BP_NAME
// 		 		cs.setString(6, "TO");//V_SEND_TYPE
// 		 		cs.setString(7, V_USR_ID);//V_USR_ID
// 		 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
// 		 		cs.executeQuery();
			}
			message.setRecipients(Message.RecipientType.TO, recipientAddress);
			
			if(!V_MAIL_CC.trim().equals("")){
				String[] ccList = V_MAIL_CC.split(",");
				InternetAddress[] ccAddress = new InternetAddress[ccList.length];
				count = 0;
				for (String cc : ccList) {
					ccAddress[count] = new InternetAddress(cc.trim());
				    count++;
				    
// 				    cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
// 			 		cs.setString(1, V_COMP_ID);//V_COMP_ID
// 			 		cs.setString(2, V_TYPE); //V_TYPE
// 			 		cs.setString(3, V_BP_CD);//V_BP_CD
// 			 		cs.setString(4, cc.trim());//V_BP_EMAIL
// 			 		cs.setString(5, "");//V_BP_NAME
// 			 		cs.setString(6, "CC");//V_SEND_TYPE
// 			 		cs.setString(7, V_USR_ID);//V_USR_ID
// 			 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
// 			 		cs.executeQuery();
				}
				message.setRecipients(Message.RecipientType.CC, ccAddress);
			}
			
			if(!V_MAIL_BCC.trim().equals("")){
				String[] bccList = V_MAIL_BCC.split(",");
				InternetAddress[] bccAddress = new InternetAddress[bccList.length];
				count = 0;
				for (String bcc : bccList) {
					bccAddress[count] = new InternetAddress(bcc.trim());
				    count++;
				    
// 				    cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
// 			 		cs.setString(1, V_COMP_ID);//V_COMP_ID
// 			 		cs.setString(2, V_TYPE); //V_TYPE
// 			 		cs.setString(3, V_BP_CD);//V_BP_CD
// 			 		cs.setString(4, cc.trim());//V_BP_EMAIL
// 			 		cs.setString(5, "");//V_BP_NAME
// 			 		cs.setString(6, "CC");//V_SEND_TYPE
// 			 		cs.setString(7, V_USR_ID);//V_USR_ID
// 			 		cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
// 			 		cs.executeQuery();
				}
				message.setRecipients(Message.RecipientType.BCC, bccAddress);
			}
					
			message.setSubject(subject);

			MimeBodyPart mbp1 = new MimeBodyPart();
			mbp1.setText(body);
			
			message.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B"));
			Multipart mp = new MimeMultipart();
			mp.addBodyPart(mbp1);

			// [파일 처리 시작] 파일 여러건일 경우 아래 반복으로 개선
// 			cs = conn.prepareCall("call USP_002_S_M_SL_MGM_DISTR(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
// 			cs.setString(1, V_COMP_ID);//V_COMP_ID
// 			cs.setString(2, "MAIL_FILE");//V_TYPE
// 			cs.setString(3, V_YYYYMM);//V_YYYYMM
// 			cs.setString(4, V_BP_CD);//V_S_BP_CD
// 			cs.setString(5, "");//V_SL_CD
// 			cs.setString(6, "");//V_SL_NM
// 			cs.setString(7, "");//V_SL_AMT
// 			cs.setString(8, "");//V_VAT_AMT
// 			cs.setString(9, "");//V_REMARK
// 			cs.setString(10, "");//V_TEMP_GL_NO
// 			cs.setString(11, V_USR_ID);//11, V_USR_ID
// 			cs.registerOutParameter(12, com.tmax.tibero.TbTypes.CURSOR);
// 			cs.setString(13, "");//V_VAT_TYPE
// 			cs.setString(14, "");//V_S_B_BP_CD
// 			cs.setString(15, "");//
// 			cs.setString(16, "");//V_BP_YN
// 			cs.setString(17, "");//V_TMP
// 			cs.executeQuery();

// 			rs = (ResultSet) cs.getObject(12);
// 			while (rs.next()) {
// 				String fileName = rs.getString("FILE_NAME");
// 				String sysFileName = rs.getString("SYS_FILE_NAME");
				
// 				MimeBodyPart mbp2 = new MimeBodyPart();
// 				FileDataSource fds = new FileDataSource(savePath+sysFileName); //파일 읽어오기
// 				mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
// 				mbp2.setFileName(fileName); //변경된걸로 가는지 확인 필요 
// 				mp.addBodyPart(mbp2); // 실제 담는부분
// 			}
			// [파일처리 끝]
			
			message.setContent(mp);
			Transport.send(message);
			
		} else if (V_TYPE.equals("MAIL_S")) {
			cs = conn.prepareCall("call USP_003_M_IV_LOC_FNS_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID 		
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, V_BP_CD);//V_BP_CD 
			cs.setString(5, "");//V_IV_TYPE 
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_ITEM_NM
			cs.setString(8, "");//V_CUR
			cs.setString(9, "");//V_XCH_RATE 
			cs.setString(10, "");//V_PRICE 
			cs.setString(11, "");//V_LOC_AMT 
			cs.setString(12, V_USR_ID);//V_USR_ID 
			cs.registerOutParameter(13, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(14, "");//V_TMP1 
			cs.setString(15, "");//V_TMP2
			cs.setString(16, "");//V_TMP3
			cs.setString(17, "");//V_TMP4
			cs.setString(18, "");//V_FNS_NO
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(12);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("MAIL_ADDR", rs.getString("MAIL_ADDR"));
				subObject.put("MAIL_CC", rs.getString("MAIL_CC"));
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
		if (cs != null)
			try {
				cs.close();
			} catch (SQLException ex) {
			}
		if (cs2 != null)
			try {
				cs2.close();
			} catch (SQLException ex) {
			}
		if (cs3 != null)
			try {
				cs3.close();
			} catch (SQLException ex) {
			}
		if (rs != null)
			try {
				rs.close();
			} catch (SQLException ex) {
			}
		if (stmt != null)
			try {
				stmt.close();
			} catch (SQLException ex) {
			}
		if (conn != null)
			try {
				conn.close();
			} catch (SQLException ex) {
			}
	}
%>


