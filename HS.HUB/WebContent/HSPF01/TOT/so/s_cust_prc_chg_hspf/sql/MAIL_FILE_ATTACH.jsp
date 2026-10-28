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
		String V_URL = request.getParameter("V_URL") == null ? "" : request.getParameter("V_URL");
		String V_FILE_NM = request.getParameter("V_FILE_NM") == null ? "" : request.getParameter("V_FILE_NM");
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
		String V_2V_YN = request.getParameter("V_2V_YN") == null ? "" : request.getParameter("V_2V_YN");
		String V_DOC_TYPE = request.getParameter("V_DOC_TYPE") == null ? "" : request.getParameter("V_DOC_TYPE");
		String V_ITEM_CD = request.getParameter("V_ITEM_CD") == null ? "" : request.getParameter("V_ITEM_CD");
		String V_YYYYMM = request.getParameter("V_YYYYMM") == null ? "" : request.getParameter("V_YYYYMM");

		//V_MAIN_SERVER_YN = "N";

		if (V_TYPE.equals("SEND_I")) {
			
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));

			String newFileName = V_CP_NO + "_CUST_" + time;
			String cvtFileName = V_CP_NO + "_CUST_" + time;

			BufferedReader b_in = null;
			URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
			HttpURLConnection con = (HttpURLConnection) obj.openConnection();
			con.setRequestMethod("GET");
			b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));

			String filename = newFileName + ".pdf";
			//String savePath = "/data/S_BL_DOC/";

			/*Path filePath = Paths.get("/data/tot_pdf/" + filename);
			Path filePathToMove = Paths.get(savePath + filename);
			boolean pathExists = Files.exists(filePath, new LinkOption[] { LinkOption.NOFOLLOW_LINKS });
			if (pathExists == true) {
				Files.move(filePath, filePathToMove);
			}*/

			String fakefile_nm = V_FILE_NM + ".pdf";
			
			/* if (!V_MAIL_CC.contains("blair@hsnetw.com")) {
				if (V_MAIL_CC.equals("")) {
					V_MAIL_CC += "blair@hsnetw.com";
				} else {
					V_MAIL_CC += ",blair@hsnetw.com";
				}
			}
			if (!V_MAIL_CC.contains("mike8736@hsnetw.com")) {
				if (V_MAIL_CC.equals("")) {
					V_MAIL_CC += "mike8736@hsnetw.com";
				} else {
					V_MAIL_CC += ",mike8736@hsnetw.com";
				}
			} */
			
			//if (V_DOC_TYPE.equals("A")) {
				cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE);//V_TYPE
				cs.setString(3, "");//V_YYYYMM
				cs.setString(4, "");//V_S_BP_CD
				cs.setString(5, "");//V_S_BP_NM
				cs.setString(6, "");//V_ITEM_CD
				cs.setString(7, "");//V_ITEM_NM
				cs.setString(8, "");//V_S_PRC
				cs.setString(9, "");//V_REMARK
				cs.setString(10, "");//V_PAY_METH
				cs.setString(11, "");//V_IN_TERMS
				cs.setString(12, V_CP_NO);//V_CP_NO
				cs.setString(13, "");//V_BF_S_PRC
				cs.setString(14, "");//V_S_PRC1
				cs.setString(15, "");//V_S_PRC2
				cs.setString(16, "");//V_UNIT
				cs.setString(17, "");//V_APLY_DT
				cs.setString(18, "");//V_APLY_DT1
				cs.setString(19, "");//V_APLY_DT2
				cs.setString(20, "");//V_CHG_DT
				cs.setString(21, "");//V_DD_CUR
				cs.setString(22, "");//V_DD_PRC
				cs.setString(23, "");//V_DD_DOC_PRC
				cs.setString(24, "");//V_DD_QTY
				cs.setString(25, "");//V_PARAM1
				cs.setString(26, V_DOC_TYPE);//V_DOC_TYPE
				cs.setString(27, "");//V_MAKER
				cs.setString(28, "");//V_LOAD_DT
				cs.setString(29, "");//V_PACKING
				cs.setString(30, "");//V_PARAM1
				cs.setString(31, "");//V_PARAM2
				cs.setString(32, "");//V_PARAM3
				cs.setString(33, "");//V_PARAM4
				cs.setString(34, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery();
			//}
			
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
			String body = "";
			
			if (!V_DOC_TYPE.equals("A")) {
				body = V_MAIL_CONTENT;
			}
			else {
			//String body = V_MAIL_CONTENT1 + V_MAIL_CONTENT2;
			String V_ITEM_NM = "";
			String V_UNIT = "";
			String V_CHG_DT = "";
			String V_BF_S_PRC = "";
			String V_S_PRC = "";
			String V_DIF_PRC = "";
			String V_S_PRC1 = "";
			String V_DIF_PRC1 = "";
			String V_APLY_DT = "";
			String V_APLY_DT1 = "";
			String V_REMARK = "";
			String V_MM = "";
			String V_BF_MM = "";
			
			body = "";
			
			cs = conn.prepareCall("call USP_003_S_CUST_PRC_CHG_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, "M_S");//V_TYPE
			cs.setString(3, "");//V_YYYYMM
			cs.setString(4, "");//V_S_BP_CD
			cs.setString(5, "");//V_S_BP_NM
			cs.setString(6, "");//V_ITEM_CD
			cs.setString(7, "");//V_ITEM_NM
			cs.setString(8, "");//V_S_PRC
			cs.setString(9, "");//V_REMARK
			cs.setString(10, "");//V_PAY_METH
			cs.setString(11, "");//V_IN_TERMS
			cs.setString(12, V_CP_NO);//V_CP_NO
			cs.setString(13, "");//V_BF_S_PRC
			cs.setString(14, "");//V_S_PRC1
			cs.setString(15, "");//V_S_PRC2
			cs.setString(16, "");//V_UNIT
			cs.setString(17, "");//V_APLY_DT
			cs.setString(18, "");//V_APLY_DT1
			cs.setString(19, "");//V_APLY_DT2
			cs.setString(20, "");//V_CHG_DT
			cs.setString(21, "");//V_DD_CUR
			cs.setString(22, "");//V_DD_PRC
			cs.setString(23, "");//V_DD_DOC_PRC
			cs.setString(24, "");//V_DD_QTY
			cs.setString(25, "");//V_PARAM1
			cs.setString(26, "");//V_PARAM2
			cs.setString(27, "");//V_MAKER
			cs.setString(28, "");//V_LOAD_DT
			cs.setString(29, "");//V_PACKING
			cs.setString(30, "");//V_PARAM1
			cs.setString(31, "");//V_PARAM2
			cs.setString(32, "");//V_PARAM3
			cs.setString(33, "");//V_PARAM4
			cs.setString(34, V_USR_ID);//V_USR_ID
			cs.registerOutParameter(35, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();
			
			rs = (ResultSet) cs.getObject(35);
			int k = 0;
			while (rs.next()) {
				V_ITEM_NM = rs.getString("ITEM_NM") == null ? "" : rs.getString("ITEM_NM");
				V_UNIT = rs.getString("UNIT") == null ? "" : rs.getString("UNIT");
				V_CHG_DT = rs.getString("CHG_DT") == null ? "" : rs.getString("CHG_DT");
				V_BF_MM = rs.getString("BF_MM") == null ? "" : rs.getString("BF_MM");
				V_MM = rs.getString("MM") == null ? "" : rs.getString("MM");
				
				V_BF_MM = Integer.parseInt(V_BF_MM) < 10 ? V_BF_MM.replaceAll("0","") : V_BF_MM;
				V_MM = Integer.parseInt(V_MM) < 10 ? V_MM.replaceAll("0","") : V_MM;
				
				if(V_UNIT.contains("원")) {
					V_BF_S_PRC = rs.getString("BF_S_PRC") == null ? "" : String.format("%,.0f", Double.parseDouble(rs.getString("BF_S_PRC")));
					V_S_PRC = rs.getString("S_PRC") == null ? "" : String.format("%,.0f", Double.parseDouble(rs.getString("S_PRC")));
					V_DIF_PRC = rs.getString("DIF_PRC") == null ? "" : String.format("%,.0f", Double.parseDouble(rs.getString("DIF_PRC")));
					V_S_PRC1 = rs.getString("S_PRC1") == null ? "" : String.format("%,.0f", Double.parseDouble(rs.getString("S_PRC1")));
					V_DIF_PRC1 = rs.getString("DIF_PRC1") == null ? "" : String.format("%,.0f", Double.parseDouble(rs.getString("DIF_PRC1")));
				} else {
					V_BF_S_PRC = rs.getString("BF_S_PRC") == null ? "" : String.format("%,.3f", Double.parseDouble(rs.getString("BF_S_PRC")));
					V_S_PRC = rs.getString("S_PRC") == null ? "" : String.format("%,.3f", Double.parseDouble(rs.getString("S_PRC")));
					V_DIF_PRC = rs.getString("DIF_PRC") == null ? "" : String.format("%,.3f", Double.parseDouble(rs.getString("DIF_PRC")));
					V_S_PRC1 = rs.getString("S_PRC1") == null ? "" : String.format("%,.3f", Double.parseDouble(rs.getString("S_PRC1")));
					V_DIF_PRC1 = rs.getString("DIF_PRC1") == null ? "" : String.format("%,.3f", Double.parseDouble(rs.getString("DIF_PRC1")));
				}
				V_APLY_DT = rs.getString("APLY_DT") == null ? "" : rs.getString("APLY_DT");
				V_APLY_DT1 = rs.getString("APLY_DT1") == null ? "" : rs.getString("APLY_DT1");
				V_REMARK = rs.getString("REMARK") == null ? "" : rs.getString("REMARK");
				
				if (!V_2V_YN.equals("T")) {
					
					if (k == 0) {
						body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div><span>" + V_MAIL_CONTENT1 + " </span><br><br>";
						body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">구분</td><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">품명</td><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">단위</td><td class=\"td_hd_text\" colspan=\"4\">판매가현황</td><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">비고</td></tr>";
						body += "<tr><td class=\"td_hd_text\" rowspan=\"2\" width=\"50\">" + V_BF_MM + "월(기존)</td><td class=\"td_hd_text\" colspan=\"3\" width=\"150\">" + V_MM + "월(변경)</td></tr>";
						body += "<tr><td class=\"td_hd_text\" width=\"50\">판매가</td><td class=\"td_hd_text\" width=\"50\">적용시점</td><td class=\"td_hd_text\" width=\"50\">차이</td></tr>";
					}
					body += "<tr><td class=\"td_hd_text\">" + V_CHG_DT + "</td><td class=\"td_hd_text\">" + V_ITEM_NM + "</td><td class=\"td_hd_text\">" + V_UNIT + "</td><td class=\"td_hd_text\">" + V_BF_S_PRC + "</td><td class=\"td_hd_text\">" + V_S_PRC + "</td><td class=\"td_hd_text\">" + V_APLY_DT + "</td><td class=\"td_hd_text\">" + V_DIF_PRC + "</td><td class=\"td_hd_text\">" + V_REMARK + "</td></tr>";
					
				} else {
					
					if (k == 0) {
						body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div><span>" + V_MAIL_CONTENT1 + " </span><br><br>";
						body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">구분</td><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">품명</td><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">단위</td><td class=\"td_hd_text\" colspan=\"7\">판매가현황</td><td class=\"td_hd_text\" rowspan=\"3\" width=\"150\">비고</td></tr>";
						body += "<tr><td class=\"td_hd_text\" rowspan=\"2\" width=\"50\">" + V_BF_MM + "월(기존)</td><td class=\"td_hd_text\" colspan=\"3\" width=\"150\">" + V_MM + "월(1차)</td></td><td class=\"td_hd_text\" colspan=\"3\" width=\"150\">" + V_MM + "월(2차)</td></tr>";
						body += "<tr><td class=\"td_hd_text\" width=\"50\">판매가</td><td class=\"td_hd_text\" width=\"50\">적용시점</td><td class=\"td_hd_text\" width=\"50\">차이</td><td class=\"td_hd_text\" width=\"50\">판매가</td><td class=\"td_hd_text\" width=\"50\">적용시점</td><td class=\"td_hd_text\" width=\"50\">차이</td></tr>";
					}
					body += "<tr><td class=\"td_hd_text\">" + V_CHG_DT + "</td><td class=\"td_hd_text\">" + V_ITEM_NM + "</td><td class=\"td_hd_text\">" + V_UNIT + "</td><td class=\"td_hd_text\">" + V_BF_S_PRC + "</td><td class=\"td_hd_text\">" + V_S_PRC + "</td><td class=\"td_hd_text\">" + V_APLY_DT + "</td><td class=\"td_hd_text\">" + V_DIF_PRC + "</td><td class=\"td_hd_text\">" + V_S_PRC1 + "</td><td class=\"td_hd_text\">" + V_APLY_DT1 + "</td><td class=\"td_hd_text\">" + V_DIF_PRC1 + "</td><td class=\"td_hd_text\">" + V_REMARK + "</td></tr>";
					
				}
				k++;
			}
			
			body += "</table><br><br>";
			body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse;}table tr td.td_hd_text {border: 1px solid #444444 ; text-align:center;}table tr td.td_text {border: 1px  solid #444444;}table tr td.td_num {border: 1px solid #444444; text-align:right;}table tr td.td_num_red {border: 1px solid #444444; text-align:right; color:white; background-color: red;}table tr td.td_num_green {border: 1px solid #444444; text-align:right; background-color:#B7FA7F;}table tr td.td_num_yellow {border: 1px solid #444444; text-align:right; background-color:yellow;}table tr td.td_percent {border: 1px solid #444444; text-align:center;}</style> </head> <html><div style=\"\"><div><span>" + V_MAIL_CONTENT2 + " </span><br><br>";
			
			}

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
			FileDataSource fds = new FileDataSource("/data/tot_pdf/" + filename); //파일 읽어오기
			mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
			//mbp2.setFileName(MimeUtility.encodeText(fakefile_nm, "euc-kr", "B"));
			// mbp2.setFileName(fakefile_nm);
			// 파일명을 RFC2231(filename*=UTF-8'')로 직접 지정한다.
			// RFC2047 인코딩 워드(=?UTF-8?B?...?=, MimeUtility.encodeText) 방식은 파일명이 길면
			// 여러 워드로 쪼개지고 파라미터 값에서 '?' 구분자가 깨져 수신측(MS365/Outlook)이 디코딩하지 못한다.
			String rfc2231Name = URLEncoder.encode(fakefile_nm, "UTF-8").replace("+", "%20").replace("*", "%2A");
			mbp2.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + rfc2231Name);
			mp.addBodyPart(mbp2);
			
			if (V_DOC_TYPE.equals("A")) {
				sql = " SELECT BP_CD, SEQ, TYPE_CD, FILE_NAME, FILE_IN_SYSTEM_NM, INSRT_DT ";
				sql = sql + " FROM B_BIZ_ITEM_HSPF_FILE ";
				sql = sql + " WHERE BP_CD = '" + V_BP_CD + "' ";
				sql = sql + " AND TYPE_CD = 'PRC' ";
				sql = sql + " AND ITEM_CD IN (" + V_ITEM_CD + ")";
				sql = sql + " AND YYYYMM = '" + V_YYYYMM + "' ";
				sql = sql + " ORDER BY INSRT_DT DESC; ";
				rs = stmt.executeQuery(sql);
				
				while (rs.next()) {
					MimeBodyPart mbp3 = new MimeBodyPart();
					FileDataSource fds3 = new FileDataSource("/data/B_BIZ_HSPF/" + rs.getString("FILE_IN_SYSTEM_NM")); //파일 읽어오기
					mbp3.setDataHandler(new DataHandler(fds3)); //파일 첨부
					//mbp3.setFileName(MimeUtility.encodeText("정정인보이스.pdf", "euc-kr", "B"));
					// mbp3.setFileName(rs.getString("FILE_NAME"));
					// 파일명을 RFC2231(filename*=UTF-8'')로 직접 지정
					String rfc2231Name3 = URLEncoder.encode(rs.getString("FILE_NAME"), "UTF-8").replace("+", "%20").replace("*", "%2A");
					mbp3.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + rfc2231Name3);
					mp.addBodyPart(mbp3);
				}
			}
			
			/*
						MimeBodyPart mbp3 = new MimeBodyPart();
						FileDataSource fds3 = new FileDataSource("/data/B_BIZ_HSPF/" + filename); //파일 읽어오기
						mbp3.setDataHandler(new DataHandler(fds3)); //파일 첨부
						//mbp3.setFileName(MimeUtility.encodeText("정정인보이스.pdf", "euc-kr", "B"));
						mbp3.setFileName("정정인보이스.pdf");
						multipart.addBodyPart(mbp3);
			*/

			message.setContent(mp);
			Transport.send(message);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("메일 전송이 완료되었습니다.");
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("ADDR")) {
			String sql = "";
			sql += " SELECT EMP_NAME, EMAIL FROM S_CUST_BP_MAIL_HSPF ";
			sql += " WHERE BP_CD = '" + V_BP_CD + "' AND COMP_ID = '" + V_COMP_ID + "' AND SEND_TYPE = 'TO'";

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
			sql += " SELECT DISTINCT EMP_NAME, EMAIL FROM ( ";
			sql += " SELECT EMP_NAME, EMAIL FROM S_CUST_BP_MAIL_HSPF ";
			sql += " WHERE BP_CD = '" + V_BP_CD + "' AND COMP_ID = '" + V_COMP_ID + "' AND SEND_TYPE = 'CC'";
			sql += " UNION ALL ";
			sql += " SELECT USR_NM AS EMP_NAME, EMAIL FROM Z_USR_INFO_HSPF ";
			sql += " WHERE BP_CD = '00000' AND COMP_ID = '" + V_COMP_ID + "' AND USR_NM IN ('이재원', '이선진', '정재오') AND ROLE_CD = 'AD_HSPF_SWM' ";
			sql += " ) ";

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


