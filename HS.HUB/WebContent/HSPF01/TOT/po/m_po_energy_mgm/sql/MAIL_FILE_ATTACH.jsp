<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Path"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="javax.mail.internet.MimeUtility"%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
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
		String V_URL = request.getParameter("V_URL");
		String V_BP_CD = request.getParameter("V_BP_CD");
		String V_MAST_PO_NO = request.getParameter("V_MAST_PO_NO");
		String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
		String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR");
		String V_MAIL_CC = request.getParameter("V_MAIL_CC");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT");
		
		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
		String V_PO_CFM_DT = request.getParameter("V_PO_CFM_DT") == null ? "" : request.getParameter("V_PO_CFM_DT").substring(0, 10);

		if (V_TYPE.equals("SEND_I")) {
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));
// 			String newFileName = V_PO_CFM_DT+"_"+V_MAST_PO_NO+'_'+time;
// 			String newFileName = V_PO_CFM_DT+"_"+V_M_BP_NM+"_"+V_MAST_PO_NO;

			String newFileName = V_M_BP_NM+"_"+V_MAST_PO_NO+"_"+time;
			String testFileName = V_M_BP_NM+"_"+V_MAST_PO_NO;
			V_M_BP_NM = URLEncoder.encode(V_M_BP_NM,"euc-kr");
			String cvtFileName = V_M_BP_NM+"_"+V_MAST_PO_NO+"_"+time;
			
			BufferedReader b_in = null;
			URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
			HttpURLConnection con = (HttpURLConnection) obj.openConnection();
			con.setRequestMethod("GET");
			b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));

			String savePath = "/data/tot_pdf/";
			String filename = newFileName + ".pdf";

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

			//그룹웨어
			// 			String host = "123.142.124.146";
			// 			int port = 25;
			// 			final String username = "admin";
			// 			final String password = "hsnadmin";
			
			//MS365
			String host = "smtp.office365.com";
			int port = 587;
// 			final String username = "rpa@hsnetw.com";
// 			final String password = "ghktmd10$*";

			final String username = V_MAIL_FROM;
			final String password = aesUtil.decrypt(rsPassword);

			System.setProperty("mail.mime.splitlongparameters", "false");
			
			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
			props.put("mail.smtp.ssl.enable", "false");
			props.put("mail.smtp.ssl.trust", host);
// 			props.put("mail.debug.auth", "true");
			props.put("mail.smtp.starttls.enable", "true"); //MS365
			
			props.put("mail.mime.charset", "EUC-KR");
			

			Session session2 = Session.getInstance(props, new javax.mail.Authenticator() {
				String	id	= username;
				String	pw	= password;

				protected javax.mail.PasswordAuthentication getPasswordAuthentication()
				{
					return new javax.mail.PasswordAuthentication(id, pw);
				}
			});
// 			session2.setDebug(true);
			String subject = V_MAIL_TITLE;
			String body = V_MAIL_CONTENT;
			// 			String body = "<SPAN style=\"FONT-SIZE: 14pt\">";
			// 			body += V_MAIL_CONTENT;
			// 			body += "</SPAN><DIV>&nbsp;</DIV>";

			MimeMessage message = new MimeMessage(session2);
			message.setFrom(new InternetAddress(V_MAIL_FROM));

			String[] recipientList = V_MAIL_ADDR.split(",");
			InternetAddress[] recipientAddress = new InternetAddress[recipientList.length];
			int count = 0;
			for (String recipient : recipientList) {
				recipientAddress[count] = new InternetAddress(recipient.trim());
				count++;

				cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE); //V_TYPE
				cs.setString(3, V_BP_CD);//V_BP_CD
				cs.setString(4, recipient.trim());//V_BP_EMAIL
				cs.setString(5, "");//V_BP_NAME
				cs.setString(6, "TO");//V_SEND_TYPE
				cs.setString(7, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			}
			message.setRecipients(Message.RecipientType.TO, recipientAddress);

			if (!V_MAIL_CC.trim().equals("")) {
				String[] ccList = V_MAIL_CC.split(",");
				InternetAddress[] ccAddress = new InternetAddress[ccList.length];
				count = 0;
				for (String cc : ccList) {
					ccAddress[count] = new InternetAddress(cc.trim());
					count++;

					cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE); //V_TYPE
					cs.setString(3, V_BP_CD);//V_BP_CD
					cs.setString(4, cc.trim());//V_BP_EMAIL
					cs.setString(5, "");//V_BP_NAME
					cs.setString(6, "CC");//V_SEND_TYPE
					cs.setString(7, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery();
				}
				message.setRecipients(Message.RecipientType.CC, ccAddress);
			}

			InternetAddress[] bccMailAddr = { new InternetAddress(V_MAIL_FROM) };
			message.setRecipients(Message.RecipientType.BCC, bccMailAddr);

			//	 		InternetAddress[] address = { new InternetAddress(V_EMAIL) };
			//	 		message.setRecipients(Message.RecipientType.TO, address);
			message.setSubject(subject);

			MimeBodyPart mbp1 = new MimeBodyPart();
			mbp1.setText(body);

			// [파일 처리 시작] 파일 여러건일 경우 아래 반복으로 개선
			MimeBodyPart mbp2 = new MimeBodyPart();
			//	 		FileDataSource fds = new FileDataSource("\\\\123.142.124.170\\data\\apache\\webapps\\ROOT\\aireport\\tot_pdf\\"+filename); //파일 읽어오기
			FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
			mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
// 			mbp2.setFileName(MimeUtility.encodeText(fds.getName(), "euc-kr","B"));

			props.setProperty("mail.mime.encodeparameters", "false");
			props.setProperty("mail.mime.allowutf8", "false");
			
			mbp2.setFileName(fds.getName());
// 			mbp2.setFileName(MimeUtility.encodeText(fds.getName(), "euc-kr", "B"));
			
			
			File attach_file = new File(savePath + filename);
			String attach_file_name = attach_file.getName();
			Path f_path = Paths.get(attach_file.getCanonicalPath());
			String m_type = Files.probeContentType(f_path);
			mbp2.setHeader("Content-Type", m_type);
			
			mbp2.setHeader("Content-Transfer-Encoding", "base64");
			
// 			mbp2.setDescription(attach_file_name.split("\\.")[0], "EUC-KR");
			//https://m.blog.naver.com/PostView.naver?isHttpsRedirect=true&blogId=grinbi0921&logNo=220988118445 참고함
			
			// [파일처리 끝]

			message.setSubject(MimeUtility.encodeText(subject, "euc-kr", "B"));
			Multipart mp = new MimeMultipart();
			mp.addBodyPart(mbp2);
			mp.addBodyPart(mbp1);

			message.setContent(mp);
			Transport.send(message);

		} else if (V_TYPE.equals("SEND_S")) {
			cs = conn.prepareCall("call USP_B_H_BP_MAIL_ADDR(?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE); //V_TYPE
			cs.setString(3, V_BP_CD);//V_BP_CD
			cs.setString(4, "");//V_BP_EMAIL
			cs.setString(5, "");//V_BP_NAME
			cs.setString(6, "");//V_SEND_TYPE
			cs.setString(7, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(8, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(8);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("TO_ADDR", rs.getString("TO_ADDR"));
				subObject.put("CC_ADDR", rs.getString("CC_ADDR"));
				jsonArray.add(subObject);
			}

			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("TITLE") || V_TYPE.equals("CONTENT")) {
			String sql = "";
			sql += " SELECT NVL(NAME, TEXT) NAME, TEXT FROM B_H_BP_MAIL_TEMPLATE ";
			sql += " WHERE USER_ID='" + V_USR_ID + "' AND KIND = '" + V_TYPE + "' ORDER BY SEQ ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				subObject = new JSONObject();
				subObject.put("DTL_CD", rs.getString("TEXT"));
				subObject.put("DTL_NM", rs.getString("NAME"));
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


