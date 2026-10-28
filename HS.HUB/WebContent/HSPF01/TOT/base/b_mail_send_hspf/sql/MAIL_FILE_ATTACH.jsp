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

<%@ page import="java.util.ArrayList"%>
<%@ page import="java.util.List"%>
<%@ page import="java.util.Arrays"%>
<%@ page import="java.util.zip.ZipEntry"%>
<%@ page import="java.util.zip.ZipOutputStream"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	ResultSet sub_rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {

		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_CP_NO = request.getParameter("V_CP_NO") == null ? "" : request.getParameter("V_CP_NO");
		String V_DEPT_CD = request.getParameter("V_DEPT_CD") == null ? "" : request.getParameter("V_DEPT_CD");
		
		String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
 		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
 		String V_MAIL_CONTENT_SAVE = request.getParameter("V_MAIL_CONTENT_SAVE") == null ? "" : request.getParameter("V_MAIL_CONTENT_SAVE");
 		String V_MAIL_ADDR = "";
 		String V_MAIL_CC = "";
 		String V_MAIL_BCC = "";
 		String sql = "";
 		String V_BP_CD = "";
 		String V_EMP_NAME = "";
		
		if (V_TYPE.equals("MAIL")) {
			
			String subject = V_MAIL_TITLE;
			String body = V_MAIL_CONTENT;
			
			AES256Util aesUtil = new AES256Util();
			sql = "";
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
			props.put("mail.smtp.starttls.enable", "true");
			//로컬인경우에만
			//props.put("mail.smtp.ssl.protocols", "TLSv1.2");
			
			Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
				String	id	= username;
				String	pw	= password;

				protected javax.mail.PasswordAuthentication getPasswordAuthentication()
				{
					return new javax.mail.PasswordAuthentication(id, pw);
				}
			});
			
			sql = "";
			sql += " SELECT BP_CD,LISTAGG(EMP_NAME, ',') WITHIN GROUP(ORDER BY BP_CD) AS EMP_NAME ";
			sql += " FROM S_CUST_PRC_CHG_MAP_HSPF ";
			sql += " WHERE CP_NO =? ";
			sql += " GROUP BY BP_CD ";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, V_CP_NO);
			rs = pstmt.executeQuery();

			while (rs.next()) {
				V_BP_CD = rs.getString("BP_CD");
				V_EMP_NAME = rs.getString("EMP_NAME");
				String[] V_EMP_NAME_ARR = V_EMP_NAME.split(",");
				V_EMP_NAME = "'" + String.join("','", V_EMP_NAME_ARR) + "'";
				V_MAIL_ADDR = "";
				V_MAIL_CC = "";
				V_MAIL_BCC = "";
				
				
				if (V_DEPT_CD.equals("3114")) {
					sql = "";
					sql += "  SELECT A.BP_CD                                                               ";
					sql += "     , LISTAGG(A.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_ADDR       ";
					sql += "     , LISTAGG(B.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_CC         ";
					sql += "     , LISTAGG(C.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_BCC        ";
					sql += "  FROM (SELECT * FROM S_CUST_BP_MAIL_HSPF WHERE SEND_TYPE = 'TO' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) A ";
					sql += "  LEFT OUTER JOIN (SELECT * FROM S_CUST_BP_MAIL_HSPF WHERE SEND_TYPE = 'CC' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) B ";
					sql += "  ON A.BP_CD = B.BP_CD                                                         ";
					sql += "  LEFT OUTER JOIN (SELECT * FROM S_CUST_BP_MAIL_HSPF WHERE SEND_TYPE = 'BCC' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) C ";
					sql += "  ON A.BP_CD = C.BP_CD                                                         ";
					sql += " GROUP BY A.BP_CD                                                              ";
				} else if (V_DEPT_CD.equals("3111")) {
					sql = "";
					sql += "  SELECT A.BP_CD                                                               ";
					sql += "     , LISTAGG(A.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_ADDR       ";
					sql += "     , LISTAGG(B.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_CC         ";
					sql += "     , LISTAGG(C.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_BCC        ";
					sql += "  FROM (SELECT * FROM S_CUST_BP_MAIL_SCM_HSPF WHERE SEND_TYPE = 'TO' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) A ";
					sql += "  LEFT OUTER JOIN (SELECT * FROM S_CUST_BP_MAIL_SCM_HSPF WHERE SEND_TYPE = 'CC' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) B ";
					sql += "  ON A.BP_CD = B.BP_CD                                                         ";
					sql += "  LEFT OUTER JOIN (SELECT * FROM S_CUST_BP_MAIL_SCM_HSPF WHERE SEND_TYPE = 'BCC' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) C ";
					sql += "  ON A.BP_CD = C.BP_CD                                                         ";
					sql += " GROUP BY A.BP_CD                                                              ";
				} else if (V_DEPT_CD.equals("3112")) {
					sql = "";
					sql += "  SELECT A.BP_CD                                                               ";
					sql += "     , LISTAGG(A.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_ADDR       ";
					sql += "     , LISTAGG(B.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_CC         ";
					sql += "     , LISTAGG(C.EMAIL, ',') WITHIN GROUP(ORDER BY A.BP_CD) AS MAIL_BCC        ";
					sql += "  FROM (SELECT * FROM S_CUST_BP_MAIL_SCM2_HSPF WHERE SEND_TYPE = 'TO' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) A ";
					sql += "  LEFT OUTER JOIN (SELECT * FROM S_CUST_BP_MAIL_SCM2_HSPF WHERE SEND_TYPE = 'CC' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) B ";
					sql += "  ON A.BP_CD = B.BP_CD                                                         ";
					sql += "  LEFT OUTER JOIN (SELECT * FROM S_CUST_BP_MAIL_SCM2_HSPF WHERE SEND_TYPE = 'BCC' AND BP_CD = '" + V_BP_CD + "' AND EMP_NAME IN (" + V_EMP_NAME + ")) C ";
					sql += "  ON A.BP_CD = C.BP_CD                                                         ";
					sql += " GROUP BY A.BP_CD                                                              ";
				}

				pstmt = conn.prepareStatement(sql);
				sub_rs = pstmt.executeQuery();
				
				if (sub_rs.next()) {
					if (sub_rs.getString("MAIL_ADDR") != null) {
						V_MAIL_ADDR = sub_rs.getString("MAIL_ADDR");
					}
					if (sub_rs.getString("MAIL_CC") != null) {
						V_MAIL_CC = sub_rs.getString("MAIL_CC");
					}
					if (sub_rs.getString("MAIL_BCC") != null) {
						V_MAIL_BCC = sub_rs.getString("MAIL_BCC");
					}
				}
				
				if (V_MAIN_SERVER_YN.equals("N")) {
					V_MAIL_ADDR = "yjw@hsnetw.com";
					V_MAIL_CC = "";
					V_MAIL_BCC = "";
				}
				
				if (!V_MAIL_ADDR.equals("")) {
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
					
		 			if(!V_MAIL_CC.trim().equals("")){
		 				String[] ccList = V_MAIL_CC.split(",");
		 				InternetAddress[] ccAddress = new InternetAddress[ccList.length];
		 				count = 0;
		 				for (String cc : ccList) {
		 					ccAddress[count] = new InternetAddress(cc.trim());
		 				    count++;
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
						}
						message.setRecipients(Message.RecipientType.BCC, bccAddress);
					}
							
					message.setSubject(subject);
		
					MimeBodyPart mbp1 = new MimeBodyPart();
					mbp1.setContent(body, "text/html; charset=utf-8");
					
					message.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B"));
					Multipart mp = new MimeMultipart();
					mp.addBodyPart(mbp1);
		
					message.setContent(mp);
					Transport.send(message);
				}
			}
			cs = conn.prepareCall("call USP_003_B_MAIL_SEND_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, "M");//V_TYPE
			cs.setString(3, "");//V_BP_CD
			cs.setString(4, "");//V_BP_NM
			cs.setString(5, "");//V_BIZ_TYPE
			cs.setString(6, "");//V_ORG_TYPE
			cs.setString(7, "");//V_EMP_NAME
			cs.setString(8, "");//V_TEL_NO
			cs.setString(9, "");//V_HAND_TEL
			cs.setString(10, "");//V_EMAIL
			cs.setString(11, "");//V_SEND_TYPE
			cs.setString(12, V_MAIL_TITLE);//V_PARAM1
			cs.setString(13, V_MAIL_CONTENT_SAVE);//V_PARAM2
			cs.setString(14, V_DEPT_CD);//V_PARAM3
			cs.setString(15, "");//V_PARAM4
			cs.setString(16, V_CP_NO);//V_CP_NO
			cs.setString(17, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(18, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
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


