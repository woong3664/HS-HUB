<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="java.nio.file.Path"%>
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
		String V_BP_CD = request.getParameter("V_BP_CD") == null ? "" : request.getParameter("V_BP_CD");
		String V_MAST_PO_NO = request.getParameter("V_MAST_PO_NO") == null ? "" : request.getParameter("V_MAST_PO_NO");
		String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
		String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR") == null ? "" : request.getParameter("V_MAIL_ADDR");
		String V_MAIL_CC = request.getParameter("V_MAIL_CC") == null ? "" : request.getParameter("V_MAIL_CC");
		String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
		String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");

		String V_M_BP_NM = request.getParameter("V_M_BP_NM") == null ? "" : request.getParameter("V_M_BP_NM").toUpperCase();
		String V_PO_CFM_DT = request.getParameter("V_PO_CFM_DT") == null ? "" : request.getParameter("V_PO_CFM_DT").substring(0, 10);

		if (V_TYPE.equals("SEND_I")) {
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));
			// 			String newFileName = V_PO_CFM_DT+"_"+V_MAST_PO_NO+'_'+time;
			// 			String newFileName = V_PO_CFM_DT+"_"+V_M_BP_NM+"_"+V_MAST_PO_NO;

			String newFileName = V_M_BP_NM + "_" + V_MAST_PO_NO + "_" + time;
			String testFileName = V_M_BP_NM + "_" + V_MAST_PO_NO;
			V_M_BP_NM = URLEncoder.encode(V_M_BP_NM, "euc-kr");
			String cvtFileName = V_M_BP_NM + "_" + V_MAST_PO_NO + "_" + time;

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
			try {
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

				message.setSubject(subject);

				MimeBodyPart mbp1 = new MimeBodyPart();
				mbp1.setText(body);

				// [파일 처리 시작] 파일 여러건일 경우 아래 반복으로 개선

				MimeBodyPart mbp2 = new MimeBodyPart();
				FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
				mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부

			// 파일명은 아래 Content-Disposition 에서 RFC2231(filename*=UTF-8'') 방식으로 지정한다.

				File attach_file = new File(savePath + filename);
				String attach_file_name = attach_file.getName();
				Path f_path = Paths.get(attach_file.getCanonicalPath());
				String m_type = Files.probeContentType(f_path);
				mbp2.setHeader("Content-Type", m_type);

				mbp2.setHeader("Content-Transfer-Encoding", "base64");

					// [핵심] 첨부 파일명을 RFC2231(filename*=UTF-8'')로 직접 지정한다.
					// RFC2047 인코딩 워드(=?UTF-8?B?...?=, MimeUtility.encodeText) 방식은 파일명이 길면
					// 여러 워드로 쪼개지고 파라미터 값에서 '?' 구분자가 깨져 수신측(MS365/Outlook)이 디코딩하지 못한다.
					// 헤더를 직접 구성해 mail.mime 전역 프로퍼티 누수/동시성 영향도 배제한다.
					String rfc2231Name = URLEncoder.encode(fds.getName(), "UTF-8").replace("+", "%20").replace("*", "%2A");
					mbp2.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + rfc2231Name);

				// [파일처리 끝]

			message.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B"));
			Multipart mp = new MimeMultipart();
			mp.addBodyPart(mbp2);
			mp.addBodyPart(mbp1);

				message.setContent(mp);
				int maxRetries = 10;
				long initialDelaySeconds = 2;
				for (int i = 0; i < maxRetries; i++) {
					try {
						Transport.send(message);
						break;
					} catch (javax.mail.MessagingException e) {
						if (e instanceof com.sun.mail.smtp.SMTPSendFailedException) {
							com.sun.mail.smtp.SMTPSendFailedException smtpEx = (com.sun.mail.smtp.SMTPSendFailedException) e;
							if (smtpEx.getMessage().contains("432 4.3.2")) {
								Thread.sleep(initialDelaySeconds * 1000);
								initialDelaySeconds = 2; // 지수 백오프
								continue; // 다음 재시도
							}
						}
						throw e; // 다른 MessagingException은 다시 던짐
					}
				}
			} catch (javax.mail.MessagingException e) {
				e.printStackTrace();
			}
		} else if (V_TYPE.equals("SEND_I2")) {
			
			String V_CP_NO = request.getParameter("V_CP_NO") == null ? "" : request.getParameter("V_CP_NO");
			String V_MAIL_CONTENT1 = request.getParameter("V_MAIL_CONTENT1") == null ? "" : request.getParameter("V_MAIL_CONTENT1");
			String V_MAIL_CONTENT2 = request.getParameter("V_MAIL_CONTENT2") == null ? "" : request.getParameter("V_MAIL_CONTENT2");
			String V_FILE_NM = request.getParameter("V_FILE_NM") == null ? "" : request.getParameter("V_FILE_NM");

			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));

			String newFileName = V_CP_NO + "_PO_" + time;
			String cvtFileName = V_CP_NO + "_PO_" + time;

			BufferedReader b_in = null;
			URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
			HttpURLConnection con = (HttpURLConnection) obj.openConnection();
			con.setRequestMethod("GET");
			b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));

			String filename = newFileName + ".pdf";
			String fakefile_nm = V_FILE_NM + ".pdf";

			cs = conn.prepareCall("call USP_M_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_TYPE);//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, "");//V_TEMP_ID
			cs.setString(4, "");//V_PO_DESC
			cs.setString(5, "");//V_PO_DT
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_M_BP_CD
			cs.setString(8, "");//V_CUR
			cs.setString(9, "");//V_XCH_RT
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_PRC
			cs.setString(12, "");//V_AMT
			cs.setString(13, "");//V_LOC_AMT
			cs.setString(14, "");//V_PO_TYPE
			cs.setString(15, "");//V_VAT_TYPE
			cs.setString(16, "");//V_PAY_METH
			cs.setString(17, "");//V_IN_TERMS
			cs.setString(18, "");//V_CHECK_YN
			cs.setString(19, V_CP_NO);//V_PO_NO
			cs.setString(20, "");//V_PO_SEQ
			cs.setString(21, "");//V_PO_CFM_YN
			cs.setString(22, V_MAIL_ADDR);//V_REMARK
			cs.setString(23, "");//V_HOPE_SL_CD
			cs.setString(24, "");//V_DLVY_HOPE_DT
			cs.setString(25, V_MAIL_CC);//V_SUPP_REMARK
			cs.setString(26, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(27, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(28, "");//V_GR_SL_CD
			cs.executeQuery();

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

			// RFC2231 인코딩 시 긴 파일명을 filename*0*, filename*1* 처럼 continuation 으로
			// 쪼개지 않고 단일 filename*= 한 줄로 내보내 호환성을 높인다.
			System.setProperty("mail.mime.splitlongparameters", "false");

			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
			props.put("mail.smtp.ssl.enable", "false");
			props.put("mail.smtp.ssl.trust", host);
			props.put("mail.smtp.starttls.enable", "true"); //MS365
			// 다른 메일 브랜치에서 System 전역에 남겨둔 EUC-KR 설정 누수를 막고
			// 파일명 자동 인코딩 시에도 UTF-8 을 사용하도록 고정
			props.put("mail.mime.charset", "UTF-8");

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

			String V_DLVY_HOPE_DT = "";
			String V_ITEM_NM = "";
			String V_QTY = "";
			String V_EA_QTY = "";
			String V_TEMP_ID = "";

			body = "";

			cs = conn.prepareCall("call USP_M_PO_UPLOAD_TOT_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, "M_S");//V_TYPE
			cs.setString(2, V_COMP_ID);//V_COMP_ID
			cs.setString(3, "");//V_TEMP_ID
			cs.setString(4, "");//V_PO_DESC
			cs.setString(5, "");//V_PO_DT
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_M_BP_CD
			cs.setString(8, "");//V_CUR
			cs.setString(9, "");//V_XCH_RT
			cs.setString(10, "");//V_QTY
			cs.setString(11, "");//V_PRC
			cs.setString(12, "");//V_AMT
			cs.setString(13, "");//V_LOC_AMT
			cs.setString(14, "");//V_PO_TYPE
			cs.setString(15, "");//V_VAT_TYPE
			cs.setString(16, "");//V_PAY_METH
			cs.setString(17, "");//V_IN_TERMS
			cs.setString(18, "");//V_CHECK_YN
			cs.setString(19, V_CP_NO);//V_PO_NO
			cs.setString(20, "");//V_PO_SEQ
			cs.setString(21, "");//V_PO_CFM_YN
			cs.setString(22, "");//V_REMARK
			cs.setString(23, "");//V_HOPE_SL_CD
			cs.setString(24, "");//V_DLVY_HOPE_DT
			cs.setString(25, "");//V_SUPP_REMARK
			cs.setString(26, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(27, com.tmax.tibero.TbTypes.CURSOR);
			cs.setString(28, "");//V_GR_SL_CD
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(27);
			int k = 0;
			while (rs.next()) {
				V_DLVY_HOPE_DT = rs.getString("DLVY_HOPE_DT") == null ? "" : rs.getString("DLVY_HOPE_DT");
				V_ITEM_NM = rs.getString("ITEM_NM") == null ? "" : rs.getString("ITEM_NM");
				V_QTY = rs.getString("QTY") == null ? "" : rs.getString("QTY");
				V_EA_QTY = rs.getString("EA_QTY") == null ? "" : rs.getString("EA_QTY");
				V_TEMP_ID = rs.getString("TEMP_ID") == null ? "" : rs.getString("TEMP_ID");

				if (k == 0) {
					body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div><span>" + V_MAIL_CONTENT1 + " </span><br><br>";
					body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\" width=\"150\">입고 요청일</td><td class=\"td_hd_text\" width=\"150\">품명</td><td class=\"td_hd_text\" width=\"150\">수량</td><td class=\"td_hd_text\" width=\"100\">EA</td><td class=\"td_hd_text\" width=\"150\">URL</td></tr>";
				}
				//body += "<tr><td class=\"td_hd_text\">" + V_DLVY_HOPE_DT + "</td><td class=\"td_hd_text\">" + V_ITEM_NM + "</td><td class=\"td_hd_text\">" + V_QTY + "</td><td class=\"td_hd_text\">" + V_EA_QTY + "</td><td class=\"td_hd_text\">" + "<a href=\"http://localhost:19180/HSPF01/export/M_PO_UPLOAD_GR_RECV.jsp?V_TYPE=RECV&V_TEMP_ID=" + V_TEMP_ID + "&V_CP_NO=" + V_CP_NO + "\" target=\"_blank\">입고시 Click</a>" + "</td></tr>";
				body += "<tr><td class=\"td_hd_text\">" + V_DLVY_HOPE_DT + "</td><td class=\"td_hd_text\">" + V_ITEM_NM + "</td><td class=\"td_hd_text\">" + V_QTY + "</td><td class=\"td_hd_text\">" + V_EA_QTY + "</td><td class=\"td_hd_text\">" + "<a href=\"https://hspf.hsnetw.com/HSPF01/export/M_PO_UPLOAD_GR_RECV.jsp?V_TYPE=RECV&V_TEMP_ID=" + V_TEMP_ID + "&V_CP_NO=" + V_CP_NO + "\" target=\"_blank\">입고시 Click</a>" + "</td></tr>";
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

			message.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B"));
			Multipart mp = new MimeMultipart();
			mp.addBodyPart(mbp1);

			MimeBodyPart mbp2 = new MimeBodyPart();
			FileDataSource fds = new FileDataSource("/data/tot_pdf/" + filename); //파일 읽어오기
			mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부

			// [핵심] 첨부 파일명을 RFC2231(filename*=UTF-8'')로 직접 지정한다. (SEND_I 브랜치와 동일 방식)
			// RFC2047 인코딩 워드(=?UTF-8?B?...?=, MimeUtility.encodeText) 방식은 파일명이 길면
			// 여러 워드로 쪼개지고 파라미터 값에서 '?' 구분자가 깨져 수신측(MS365/Outlook)이 디코딩하지 못한다.
			// 헤더를 직접 구성해 mail.mime 전역 프로퍼티 누수/동시성 영향도 배제한다.
			String rfc2231Name = URLEncoder.encode(fakefile_nm, "UTF-8").replace("+", "%20").replace("*", "%2A");
			mbp2.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + rfc2231Name);
			mp.addBodyPart(mbp2);

			message.setContent(mp);
			Transport.send(message);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("메일 전송이 완료되었습니다.");
			pw.flush();
			pw.close();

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


