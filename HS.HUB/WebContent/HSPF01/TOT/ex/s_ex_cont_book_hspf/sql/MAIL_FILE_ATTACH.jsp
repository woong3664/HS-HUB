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
	ResultSet sub_rs = null;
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
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		
		String V_CN_NO = request.getParameter("V_CN_NO") == null ? "" : request.getParameter("V_CN_NO");
		//로컬인경우만
		//V_MAIN_SERVER_YN = "N";
		
		String V_EMAIL = "";
		String V_EMAIL_CC = "";
		String V_MAIL_TITLE = "";
		String V_MAIL_TEXT = "";

		String V_S_BP_NM = "";
		String V_LOADING_PORT = "";
		String V_DISCHGE_PORT = "";
		String V_CONT_SIZE = "";
		String V_CONT_QTY = "";
		String V_WORK_AREA = "";
		String V_ETD = "";
		String V_ETA = "";
		String V_FORW_MAIL = "";
		String V_FORW_MAIL_CC = "";
		String V_REQ_USR_MAIL = "";
		String V_OFFER_NM = "";
		String V_FORW_BP_CD = "";
		String V_FORW_BP_CD_TEMP = "";
		

		if (V_TYPE.equals("REQ")) {
			String sql = "";
			sql += " SELECT DISTINCT A.FORW_BP_CD, E.EMAIL FORW_MAIL, E.EMAIL_CC FORW_MAIL_CC ";
			sql += " FROM S_EX_CONT_BOOK_HSPF A                                                                  ";
			sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF E                                                            ";
			sql += " ON A.FORW_BP_CD = E.BP_CD                                                                   ";
			sql += " AND A.COMP_ID = E.COMP_ID                                                                   ";
			sql += " LEFT OUTER JOIN Z_USR_INFO_HSPF F                                                           ";
			sql += " ON A.INSRT_USR_ID = F.USR_ID                                                                ";
			sql += " AND A.COMP_ID = F.COMP_ID                                                                   ";
			sql += " AND F.EMAIL IS NOT NULL                                                                     ";
			sql += " WHERE A.COMP_ID = '" + V_COMP_ID + "' ";
			sql += " AND A.CN_NO IN (" + V_CN_NO + ") ";

			rs = stmt.executeQuery(sql);
			while (rs.next()) {
				V_FORW_BP_CD_TEMP += rs.getString("FORW_BP_CD") == null ? "" : rs.getString("FORW_BP_CD") + ",";
			}
			String[] V_FORW_BP_CD_ARR = V_FORW_BP_CD_TEMP.split(",");
			
			for (int l = 0; l < V_FORW_BP_CD_ARR.length; l++) {
				V_FORW_BP_CD = V_FORW_BP_CD_ARR[l];
				
				String body = "";
				body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse; font-family: '현대하모니 L';}table tr td.td_hd_text {border: 1px solid #444444 ; font-size:16px; font-weight:bold; text-align:center; font-family: '현대하모니 L';}table tr td.td_text {border: 1px  solid #444444; font-size:14px; font-family: '현대하모니 L';}table tr td.td_num {border: 1px solid #444444 ; font-size:14px; text-align:right; font-family: '현대하모니 L';}table tr td.td_num_red {border: 1px solid #444444 ; font-size:14px; text-align:right; color:white; background-color: red; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_num_green {border: 1px solid #444444 ; font-size:14px; text-align:right; background-color:#B7FA7F; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_num_yellow {border: 1px solid #444444 ; font-size:14px; text-align:right; background-color:yellow; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_percent {border: 1px solid #444444 ; font-size:14px; text-align:center; font-family: '현대하모니 L';}</style> </head> <html><div style=\"font-size:15px; font-family: '현대하모니 L'\"><div><span style='font-size: 14pt; font-weight: bold'> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) " + V_MAIL_TEXT + " </span><br><br>";
				body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\">법인명</td><td class=\"td_hd_text\">선적항</td><td class=\"td_hd_text\">도착항</td><td class=\"td_hd_text\">컨테이너크기</td><td class=\"td_hd_text\">컨테이너대수</td><td class=\"td_hd_text\">작업지</td><td class=\"td_hd_text\">ETD</td><td class=\"td_hd_text\">ETA</td></tr>";
				
				String sub_sql = "";
				sub_sql += " SELECT B.BP_ALIAS S_BP_NM, C.DTL_NM LOADING_PORT, D.DTL_NM DISCHGE_PORT, A.CONT_SIZE        ";
				sub_sql += " , A.CONT_QTY, A.WORK_AREA, TO_CHAR(A.ETD,'YYYY-MM-DD') ETD, TO_CHAR(A.ETA,'YYYY-MM-DD') ETA ";
				sub_sql += " , E.EMAIL FORW_MAIL, E.EMAIL_CC FORW_MAIL_CC, F.EMAIL REQ_USR_MAIL, A.OFFER_NM              ";
				sub_sql += " FROM S_EX_CONT_BOOK_HSPF A                                                                  ";
				sub_sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B                                                            ";
				sub_sql += " ON A.S_BP_CD = B.BP_CD                                                                      ";
				sub_sql += " AND A.COMP_ID = B.COMP_ID                                                                   ";
				sub_sql += " LEFT OUTER JOIN B_DTL_INFO C                                                                ";
				sub_sql += " ON A.LOADING_PORT = C.DTL_CD                                                                ";
				sub_sql += " AND A.COMP_ID = C.COMP_ID                                                                   ";
				sub_sql += " AND C.MAST_CD = 'BA07'                                                                      ";
				sub_sql += " LEFT OUTER JOIN B_DTL_INFO D                                                                ";
				sub_sql += " ON A.DISCHGE_PORT = D.DTL_CD                                                                ";
				sub_sql += " AND A.COMP_ID = D.COMP_ID                                                                   ";
				sub_sql += " AND D.MAST_CD = 'BA07'                                                                      ";
				sub_sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF E                                                            ";
				sub_sql += " ON A.FORW_BP_CD = E.BP_CD                                                                   ";
				sub_sql += " AND A.COMP_ID = E.COMP_ID                                                                   ";
				sub_sql += " LEFT OUTER JOIN Z_USR_INFO_HSPF F                                                           ";
				sub_sql += " ON A.INSRT_USR_ID = F.USR_ID                                                                ";
				sub_sql += " AND A.COMP_ID = F.COMP_ID                                                                   ";
				sub_sql += " AND F.EMAIL IS NOT NULL                                                                     ";
				sub_sql += " WHERE A.COMP_ID = '" + V_COMP_ID + "' ";
				sub_sql += " AND A.CN_NO IN (" + V_CN_NO + ") ";
				sub_sql += " AND A.FORW_BP_CD = '" + V_FORW_BP_CD + "' ";
				
				sub_rs = stmt.executeQuery(sub_sql);
				while (sub_rs.next()) {
					V_S_BP_NM = sub_rs.getString("S_BP_NM") == null ? "" : sub_rs.getString("S_BP_NM");
					V_LOADING_PORT = sub_rs.getString("LOADING_PORT") == null ? "" : sub_rs.getString("LOADING_PORT");
					V_DISCHGE_PORT = sub_rs.getString("DISCHGE_PORT") == null ? "" : sub_rs.getString("DISCHGE_PORT");
					V_CONT_SIZE = sub_rs.getString("CONT_SIZE") == null ? "" : sub_rs.getString("CONT_SIZE");
					V_CONT_QTY = sub_rs.getString("CONT_QTY") == null ? "" : sub_rs.getString("CONT_QTY");
					V_WORK_AREA = sub_rs.getString("WORK_AREA") == null ? "" : sub_rs.getString("WORK_AREA");
					V_ETD = sub_rs.getString("ETD") == null ? "" : sub_rs.getString("ETD");
					V_ETA = sub_rs.getString("ETA") == null ? "" : sub_rs.getString("ETA");
					V_OFFER_NM = sub_rs.getString("OFFER_NM") == null ? "" : sub_rs.getString("OFFER_NM");
					V_FORW_MAIL = sub_rs.getString("FORW_MAIL") == null ? "" : sub_rs.getString("FORW_MAIL");
					V_FORW_MAIL_CC = sub_rs.getString("FORW_MAIL_CC") == null ? "" : sub_rs.getString("FORW_MAIL_CC");
					
					body += "<tr><td class=\"td_hd_text\">" + V_S_BP_NM + "</td><td class=\"td_hd_text\">" + V_LOADING_PORT + "</td><td class=\"td_hd_text\">" + V_DISCHGE_PORT + "</td><td class=\"td_hd_text\">" + V_CONT_SIZE + "</td><td class=\"td_hd_text\">" + V_CONT_QTY + "</td><td class=\"td_hd_text\">" + V_WORK_AREA + "</td><td class=\"td_hd_text\">" + V_ETD + "</td><td class=\"td_hd_text\">" + V_ETA + "</td></tr>";
				}
				
				body += "</table><br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span></div></div></html>";
				
				V_EMAIL = V_FORW_MAIL;
				V_EMAIL_CC = V_FORW_MAIL_CC;
				V_MAIL_TITLE = "[화승네트웍스] 컨테이너 일정 확인 요청";
				V_MAIL_TEXT = " 에 접속하시어 아래 요청 기준 일정 정보 입력하여 주십시오.";
				
				if (V_MAIN_SERVER_YN.equals("N") || body.contains("TEST")) {
					V_EMAIL = "yjw@hsnetw.com";
					V_EMAIL_CC = "parkjb@hsnetw.com";
					body += "<br><br><span style='color:blue'>TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트</span>";
				}
				
				if (!V_EMAIL.equals("")) {

					String[] V_EMAIL_ARR = V_EMAIL.split(",");

					InternetAddress[] toAddr = new InternetAddress[V_EMAIL_ARR.length];

					boolean err = false;
					for (int i = 0; i < V_EMAIL_ARR.length; i++) {
						//올바른 메일 주소 형식인지 체크
						String regex = "^[a-z0-9A-Z._-]*@[a-z0-9A-Z]*.[a-zA-Z.]*$";
						Pattern p = Pattern.compile(regex);
						Matcher m = p.matcher(V_EMAIL_ARR[i]);
						if (m.matches()) {
							err = true;
							toAddr[i] = new InternetAddress(V_EMAIL_ARR[i]);
						}
					}

					if (err) {

						long time = System.currentTimeMillis();
						SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
						SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
						String today = dayTime.format(new Date(time));
						String now = dayTime2.format(new Date(time));

						boolean skip = false;
						String client = "";
						String subject = V_MAIL_TITLE;

						//아웃룩
						String host = "smtp.office365.com";
						int port = 587;

						final String username = "rpa@hsnetw.com";
						final String password = "ghktmd10$*";

						Properties props = System.getProperties();
						props.put("mail.smtp.host", host);
						props.put("mail.smtp.port", port);
						props.put("mail.smtp.auth", "true");
						// 			props.put("mail.smtp.ssl.enable", "false");
						props.put("mail.smtp.ssl.trust", host);
						props.put("mail.smtp.starttls.enable", "true");

						//로컬인경우만
						//props.put("mail.smtp.ssl.protocols", "TLSv1.2");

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
						// 			mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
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

						//	 		mimeMessage.setSubject(subject); //제목셋팅 
						mimeMessage.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B")); //제목셋팅 
						mimeMessage.setContent(multipart);
						Transport.send(mimeMessage); //javax.mail.Transport.send() 이용
					}
				}
			}
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("메일 전송이 완료되었습니다.");
			pw.flush();
			pw.close();
		} 
		else {
			String sql = "";
			sql += " SELECT B.BP_ALIAS S_BP_NM, C.DTL_NM LOADING_PORT, D.DTL_NM DISCHGE_PORT, A.CONT_SIZE        ";
			sql += " , A.CONT_QTY, A.WORK_AREA, TO_CHAR(A.ETD,'YYYY-MM-DD') ETD, TO_CHAR(A.ETA,'YYYY-MM-DD') ETA ";
			sql += " , E.EMAIL FORW_MAIL, E.EMAIL_CC FORW_MAIL_CC, F.EMAIL REQ_USR_MAIL, A.OFFER_NM              ";
			sql += " FROM S_EX_CONT_BOOK_HSPF A                                                                  ";
			sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF B                                                            ";
			sql += " ON A.S_BP_CD = B.BP_CD                                                                      ";
			sql += " AND A.COMP_ID = B.COMP_ID                                                                   ";
			sql += " LEFT OUTER JOIN B_DTL_INFO C                                                                ";
			sql += " ON A.LOADING_PORT = C.DTL_CD                                                                ";
			sql += " AND A.COMP_ID = C.COMP_ID                                                                   ";
			sql += " AND C.MAST_CD = 'BA07'                                                                      ";
			sql += " LEFT OUTER JOIN B_DTL_INFO D                                                                ";
			sql += " ON A.DISCHGE_PORT = D.DTL_CD                                                                ";
			sql += " AND A.COMP_ID = D.COMP_ID                                                                   ";
			sql += " AND D.MAST_CD = 'BA07'                                                                      ";
			sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF E                                                            ";
			sql += " ON A.FORW_BP_CD = E.BP_CD                                                                   ";
			sql += " AND A.COMP_ID = E.COMP_ID                                                                   ";
			sql += " LEFT OUTER JOIN Z_USR_INFO_HSPF F                                                           ";
			sql += " ON A.INSRT_USR_ID = F.USR_ID                                                                ";
			sql += " AND A.COMP_ID = F.COMP_ID                                                                   ";
			sql += " AND F.EMAIL IS NOT NULL                                                                     ";
			sql += " WHERE A.COMP_ID = '" + V_COMP_ID + "' ";
			sql += " AND A.CN_NO = '" + V_CN_NO + "' ";

			rs = stmt.executeQuery(sql);

			while (rs.next()) {
				V_S_BP_NM = rs.getString("S_BP_NM") == null ? "" : rs.getString("S_BP_NM");
				V_LOADING_PORT = rs.getString("LOADING_PORT") == null ? "" : rs.getString("LOADING_PORT");
				V_DISCHGE_PORT = rs.getString("DISCHGE_PORT") == null ? "" : rs.getString("DISCHGE_PORT");
				V_CONT_SIZE = rs.getString("CONT_SIZE") == null ? "" : rs.getString("CONT_SIZE");
				V_CONT_QTY = rs.getString("CONT_QTY") == null ? "" : rs.getString("CONT_QTY");
				V_WORK_AREA = rs.getString("WORK_AREA") == null ? "" : rs.getString("WORK_AREA");
				V_ETD = rs.getString("ETD") == null ? "" : rs.getString("ETD");
				V_ETA = rs.getString("ETA") == null ? "" : rs.getString("ETA");
				V_REQ_USR_MAIL = rs.getString("REQ_USR_MAIL") == null ? "" : rs.getString("REQ_USR_MAIL");
				V_FORW_MAIL = rs.getString("FORW_MAIL") == null ? "" : rs.getString("FORW_MAIL");
				V_FORW_MAIL_CC = rs.getString("FORW_MAIL_CC") == null ? "" : rs.getString("FORW_MAIL_CC");
				V_OFFER_NM = rs.getString("OFFER_NM") == null ? "" : rs.getString("OFFER_NM");
			}

			if (V_TYPE.equals("REQ")) { //요청
				V_EMAIL = V_FORW_MAIL;
				V_EMAIL_CC = V_FORW_MAIL_CC;
				V_MAIL_TITLE = "[화승네트웍스] 컨테이너 일정 확인 요청";
				V_MAIL_TEXT = " 에 접속하시어 아래 요청 기준 일정 정보 입력하여 주십시오.";
			} else if (V_TYPE.equals("CFM_FINAL")) { //확정
				V_EMAIL = V_FORW_MAIL;
				V_EMAIL_CC = V_FORW_MAIL_CC;
				V_MAIL_TITLE = "[화승네트웍스] 컨테이너 일정 최종 확정";
				V_MAIL_TEXT = "<br>아래 요청이 네트웍스 담당자에 의하여 최종 확정 되었습니다.";
			} else { //포워딩 확정
				V_EMAIL = V_REQ_USR_MAIL;
				//V_EMAIL_CC = "lsj@hsnetw.com";
				V_MAIL_TITLE = "[컨테이너부킹] 포워딩 컨테이너 일정 확정";
				V_MAIL_TEXT = "<br>아래 요청이 포워딩 담당자에 의하여 확정 되었습니다.";
			}

			if (V_MAIN_SERVER_YN.equals("N") || V_OFFER_NM.equals("TEST")) {
				V_EMAIL = "yjw@hsnetw.com";
				V_EMAIL_CC = "parkjb@hsnetw.com";
			}

			if (!V_EMAIL.equals("")) {

				String[] V_EMAIL_ARR = V_EMAIL.split(",");

				InternetAddress[] toAddr = new InternetAddress[V_EMAIL_ARR.length];

				boolean err = false;
				for (int i = 0; i < V_EMAIL_ARR.length; i++) {
					//올바른 메일 주소 형식인지 체크
					String regex = "^[a-z0-9A-Z._-]*@[a-z0-9A-Z]*.[a-zA-Z.]*$";
					Pattern p = Pattern.compile(regex);
					Matcher m = p.matcher(V_EMAIL_ARR[i]);
					if (m.matches()) {
						err = true;
						toAddr[i] = new InternetAddress(V_EMAIL_ARR[i]);
					}
				}

				if (err) {

					long time = System.currentTimeMillis();
					SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
					SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
					String today = dayTime.format(new Date(time));
					String now = dayTime2.format(new Date(time));

					boolean skip = false;
					String client = "";
					String subject = V_MAIL_TITLE;

					String body = "";
					body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse; font-family: '현대하모니 L';}table tr td.td_hd_text {border: 1px solid #444444 ; font-size:16px; font-weight:bold; text-align:center; font-family: '현대하모니 L';}table tr td.td_text {border: 1px  solid #444444; font-size:14px; font-family: '현대하모니 L';}table tr td.td_num {border: 1px solid #444444 ; font-size:14px; text-align:right; font-family: '현대하모니 L';}table tr td.td_num_red {border: 1px solid #444444 ; font-size:14px; text-align:right; color:white; background-color: red; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_num_green {border: 1px solid #444444 ; font-size:14px; text-align:right; background-color:#B7FA7F; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_num_yellow {border: 1px solid #444444 ; font-size:14px; text-align:right; background-color:yellow; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_percent {border: 1px solid #444444 ; font-size:14px; text-align:center; font-family: '현대하모니 L';}</style> </head> <html><div style=\"font-size:15px; font-family: '현대하모니 L'\"><div><span style='font-size: 14pt; font-weight: bold'> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) " + V_MAIL_TEXT + " </span><br><br>";
					body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\">법인명</td><td class=\"td_hd_text\">선적항</td><td class=\"td_hd_text\">도착항</td><td class=\"td_hd_text\">컨테이너크기</td><td class=\"td_hd_text\">컨테이너대수</td><td class=\"td_hd_text\">작업지</td><td class=\"td_hd_text\">ETD</td><td class=\"td_hd_text\">ETA</td></tr><tr><td class=\"td_hd_text\">" + V_S_BP_NM + "</td><td class=\"td_hd_text\">" + V_LOADING_PORT + "</td><td class=\"td_hd_text\">" + V_DISCHGE_PORT + "</td><td class=\"td_hd_text\">" + V_CONT_SIZE + "</td><td class=\"td_hd_text\">" + V_CONT_QTY + "</td><td class=\"td_hd_text\">" + V_WORK_AREA + "</td><td class=\"td_hd_text\">" + V_ETD + "</td><td class=\"td_hd_text\">" + V_ETA + "</td></tr></table>";
					body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span></div></div></html>";

					if (V_MAIN_SERVER_YN.equals("N")) {
						body += "<br><br><span style='color:blue'>TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트TEST테스트</span>";
					}

					//아웃룩
					String host = "smtp.office365.com";
					int port = 587;

					final String username = "rpa@hsnetw.com";
					final String password = "ghktmd10$*";

					Properties props = System.getProperties();
					props.put("mail.smtp.host", host);
					props.put("mail.smtp.port", port);
					props.put("mail.smtp.auth", "true");
					// 			props.put("mail.smtp.ssl.enable", "false");
					props.put("mail.smtp.ssl.trust", host);
					props.put("mail.smtp.starttls.enable", "true");

					//로컬인경우만
					//props.put("mail.smtp.ssl.protocols", "TLSv1.2");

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
					// 			mimeMessage.setRecipient(Message.RecipientType.TO, new InternetAddress(recipient));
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

					//	 		mimeMessage.setSubject(subject); //제목셋팅 
					mimeMessage.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B")); //제목셋팅 
					mimeMessage.setContent(multipart);
					Transport.send(mimeMessage); //javax.mail.Transport.send() 이용

					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("메일 전송이 완료되었습니다.");
					pw.flush();
					pw.close();

				} else {
					response.setContentType("text/plain; charset=UTF-8");
					PrintWriter pw = response.getWriter();
					pw.print("부적절한 이메일입니다. 이메일 주소를 확인해주세요.");
					pw.flush();
					pw.close();
				}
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
		if (sub_rs != null) try {
			sub_rs.close();
		} catch (SQLException ex) {}
		if (stmt != null) try {
			stmt.close();
		} catch (SQLException ex) {}
		if (conn != null) try {
			conn.close();
		} catch (SQLException ex) {}
	}
%>


