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
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		
		if (V_TYPE.equals("SEND_I")) {
			String V_URL = request.getParameter("V_URL") == null ? "" : request.getParameter("V_URL");
			String V_DD_NO = request.getParameter("V_DD_NO") == null ? "" : request.getParameter("V_DD_NO");
			String V_MAIL_ADDR = request.getParameter("V_MAIL_ADDR") == null ? "" : request.getParameter("V_MAIL_ADDR");
			String V_MAIL_CC = request.getParameter("V_MAIL_CC") == null ? "" : request.getParameter("V_MAIL_CC");
			String V_MAIL_TITLE = request.getParameter("V_MAIL_TITLE") == null ? "" : request.getParameter("V_MAIL_TITLE");
			String V_MAIL_CONTENT = request.getParameter("V_MAIL_CONTENT") == null ? "" : request.getParameter("V_MAIL_CONTENT");
			String V_MAIL_FROM = request.getParameter("V_MAIL_FROM") == null ? "" : request.getParameter("V_MAIL_FROM");
			
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));
	
			String newFileName = V_DD_NO + "_DASUNG_" + time;
			String cvtFileName = V_DD_NO + "_DASUNG_" + time;
			
			BufferedReader b_in = null;
			URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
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

			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
			props.put("mail.smtp.ssl.enable", "false");
			props.put("mail.smtp.ssl.trust", host);
// 			props.put("mail.debug.auth", "true");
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

				/* cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
				cs.setString(1, V_COMP_ID);//V_COMP_ID
				cs.setString(2, V_TYPE); //V_TYPE
				cs.setString(3, V_BP_CD);//V_BP_CD
				cs.setString(4, V_BP_FORWARD);//V_BP_FORWARD
				cs.setString(5, recipient.trim());//V_BP_EMAIL
				cs.setString(6, "");//V_BP_NAME
				cs.setString(7, "TO");//V_SEND_TYPE
				cs.setString(8, V_USR_ID);//V_USR_ID
				cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
				cs.executeQuery(); */
			}
			message.setRecipients(Message.RecipientType.TO, recipientAddress);

			if (!V_MAIL_CC.trim().equals("")) {
				String[] ccList = V_MAIL_CC.split(",");
				InternetAddress[] ccAddress = new InternetAddress[ccList.length];
				count = 0;
				for (String cc : ccList) {
					ccAddress[count] = new InternetAddress(cc.trim());
					count++;

					/* cs = conn.prepareCall("call USP_B_H_INV_MAIL_ADDR(?,?,?,?,?,?,?,?,?)");
					cs.setString(1, V_COMP_ID);//V_COMP_ID
					cs.setString(2, V_TYPE); //V_TYPE
					cs.setString(3, V_BP_CD);//V_BP_CD
					cs.setString(4, V_BP_FORWARD);//V_BP_FORWARD
					cs.setString(5, cc.trim());//V_BP_EMAIL
					cs.setString(6, "");//V_BP_NAME
					cs.setString(7, "CC");//V_SEND_TYPE
					cs.setString(8, V_USR_ID);//V_USR_ID
					cs.registerOutParameter(9, com.tmax.tibero.TbTypes.CURSOR);
					cs.executeQuery(); */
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
			//	 		FileDataSource fds = new FileDataSource("\\\\123.142.124.170\\data\\apache\\webapps\\ROOT\\aireport\\tot_pdf\\"+filename); //파일 읽어오기
			FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
			mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
//			mbp2.setFileName(MimeUtility.encodeText(fds.getName(), "euc-kr","B"));
			
			SimpleDateFormat sdFormat = new SimpleDateFormat("yyyyMMdd");
			Date nowDate = new Date();
			String tempDate = sdFormat.format(nowDate);
			
			//mbp2.setFileName(MimeUtility.encodeText("대정창고발주서_" + tempDate + ".pdf", "euc-kr", "B"));
			mbp2.setFileName("대정창고발주서_" + tempDate + ".pdf");
 			mp.addBodyPart(mbp2);
			
			/* String filename = "";
			String fakefilename = "";
			
			sql = ""; 
			sql += " SELECT FILE_IN_SYSTEM_NM, FILE_NAME ";
			sql += " FROM S_BL_DOC_FILE_TOT_HSPF";
			sql += " WHERE COMP_ID =? AND INV_NO =? AND DOC_TYPE NOT LIKE '%EXP%' ";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, V_COMP_ID);
			pstmt.setString(2, V_INV_NO);
			//pstmt.setString(3, "INV");
			rs = pstmt.executeQuery();

			while (rs.next()) {
				filename = rs.getString("FILE_IN_SYSTEM_NM");
				fakefilename = rs.getString("FILE_NAME");
				MimeBodyPart mbp2 = new MimeBodyPart();
				FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
				mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
	 			mbp2.setFileName(MimeUtility.encodeText(fakefilename, "euc-kr", "B"));
	 			mp.addBodyPart(mbp2);
			} */
			//mp.addBodyPart(mbp2);

			message.setContent(mp);
			Transport.send(message);
			
			//메일 마지막으로 보낸 시점 알기 위해
			/* sql = ""; 
			sql += " INSERT INTO S_INV_MAIL_SEND_HISTORY (COMP_ID,INV_NO,MAIL_ARR,CC_ARR,INSRT_USR_ID,INSRT_DT) ";
			sql += " SELECT ?, ?, ?, ?, ?, SYSDATE ";
			sql += " FROM DUAL ";

			pstmt = conn.prepareStatement(sql);
			pstmt.setString(1, V_COMP_ID);
			pstmt.setString(2, V_INV_NO);
			pstmt.setString(3, V_MAIL_ADDR);
			pstmt.setString(4, V_MAIL_CC);
			pstmt.setString(5, V_USR_ID);
			rs = pstmt.executeQuery(); */
			
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("메일 전송이 완료되었습니다.");
			pw.flush();
			pw.close();

		} else {

		String V_REQ_NO = request.getParameter("V_REQ_NO") == null ? "" : request.getParameter("V_REQ_NO");
		String V_EMAIL = "";
		String V_EMAIL_CC = "";
		String V_MAIL_TITLE = "";
		String V_MAIL_TEXT = "";
		
		String V_REQ_DT = "";
		String V_REQ_DT_KOR = "";
		String V_REQ_USR_NM = "";
		String V_ITEM_TYPE_NM = "";
		String V_S_BP_NM = "";
		String V_FORW_BP_NM = "";
		String V_CONT_TYPE = "";
		String V_WK_TIME = "";
		String V_ENTER_TIME = "";
		String V_CAR = "";
		String V_CAR_USR = "";
		String V_CONT_NO = "";
		String V_SEAL_NO = "";
		String V_CFM_EMAIL = "";
		String V_REQ_USR_MAIL = "";
		String V_FORW_MAIL = "";
		String V_FORW_MAIL_CC = "";
		
		String sql = "";
		sql += " SELECT TO_CHAR(A.REQ_DT,'YYYY-MM-DD') REQ_DT, TO_CHAR(A.REQ_DT,'MM')||'월'||TO_CHAR(A.REQ_DT,'DD')||'일' AS REQ_DT_KOR, B.USR_NM REQ_USR_NM";
		sql += " ,CASE WHEN A.ITEM_TYPE_CD = 'A' THEN '원자재' ELSE '자동차부품' END ITEM_TYPE_NM                                         ";
		sql += " ,NVL(D.BP_ALIAS,C.BP_NM) AS S_BP_NM,E.BP_ALIAS FORW_BP_NM,A.CONT_TYPE,A.WK_HH||':'||A.WK_MM WK_TIME              ";
		sql += " ,A.ENTER_HH||':'||A.ENTER_MM ENTER_TIME,A.CAR,A.CAR_USR,A.CONT_NO,A.SEAL_NO                                      ";
		sql += " ,CASE WHEN A.ITEM_TYPE_CD='A' THEN 'bjg@hsnetw.com,msk@hsnetw.com' ELSE 'youna1235@hsnetw.com' END CFM_EMAIL                                      ";
		sql += " , B.EMAIL REQ_USR_MAIL, E.EMAIL FORW_MAIL, E.EMAIL_CC FORW_MAIL_CC                                      ";
		sql += " FROM S_DN_SHR_PLAN_HSPF A                                                                                        ";
		sql += " LEFT OUTER JOIN Z_USR_INFO_HSPF B                                                                                ";
		sql += " ON A.INSRT_USR_ID = B.USR_ID                                                                                     ";
		sql += " AND A.COMP_ID = B.COMP_ID                                                                                        ";
		sql += " LEFT OUTER JOIN B_BIZ_HSPF C                                                                                     ";
		sql += " ON A.S_BP_CD = C.BP_CD                                                                                           ";
		sql += " AND A.COMP_ID = C.COMP_ID                                                                                        ";
		sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF D                                                                                 ";
		sql += " ON A.S_BP_CD = D.BP_CD                                                                                           ";
		sql += " AND A.COMP_ID = D.COMP_ID                                                                                        ";
		sql += " LEFT OUTER JOIN S_INV_BIZ_HSPF E                                                                                 ";
		sql += " ON A.FORW_BP_CD = E.BP_CD                                                                                        ";
		sql += " AND A.COMP_ID = E.COMP_ID                                                                                        ";
		sql += " LEFT OUTER JOIN S_DN_DIREC_HDR_HSPF F                                                                            ";
		sql += " ON A.REQ_NO = F.REQ_NO                                                                                           ";
		sql += " AND A.COMP_ID = F.COMP_ID                                                                                        ";
		sql += " AND A.REQ_DT = F.DD_DT                                                                                           ";
		sql += " WHERE A.COMP_ID = '" + V_COMP_ID + "' ";
		sql += " AND A.REQ_NO = '" + V_REQ_NO + "' ";
		sql += " ORDER BY A.REQ_DT, A.WK_HH, A.WK_MM;                                                                             ";
		
		rs = stmt.executeQuery(sql);

		while (rs.next()) {
			V_REQ_DT = rs.getString("REQ_DT") == null ? "" : rs.getString("REQ_DT");
			V_REQ_DT_KOR = rs.getString("REQ_DT_KOR") == null ? "" : rs.getString("REQ_DT_KOR");
			V_REQ_USR_NM = rs.getString("REQ_USR_NM") == null ? "" : rs.getString("REQ_USR_NM");
			V_ITEM_TYPE_NM = rs.getString("ITEM_TYPE_NM") == null ? "" : rs.getString("ITEM_TYPE_NM");
			V_S_BP_NM = rs.getString("S_BP_NM") == null ? "" : rs.getString("S_BP_NM");
			V_FORW_BP_NM = rs.getString("FORW_BP_NM") == null ? "" : rs.getString("FORW_BP_NM");
			V_CONT_TYPE = rs.getString("CONT_TYPE") == null ? "" : rs.getString("CONT_TYPE");
			V_WK_TIME = rs.getString("WK_TIME") == null ? "" : rs.getString("WK_TIME");
			V_ENTER_TIME = rs.getString("ENTER_TIME") == null ? "" : rs.getString("ENTER_TIME");
			V_CAR = rs.getString("CAR") == null ? "" : rs.getString("CAR");
			V_CAR_USR = rs.getString("CAR_USR") == null ? "" : rs.getString("CAR_USR");
			V_CONT_NO = rs.getString("CONT_NO") == null ? "" : rs.getString("CONT_NO");
			V_SEAL_NO = rs.getString("SEAL_NO") == null ? "" : rs.getString("SEAL_NO");
			V_CFM_EMAIL = rs.getString("CFM_EMAIL") == null ? "" : rs.getString("CFM_EMAIL");
			V_REQ_USR_MAIL = rs.getString("REQ_USR_MAIL") == null ? "" : rs.getString("REQ_USR_MAIL");
			V_FORW_MAIL = rs.getString("FORW_MAIL") == null ? "" : rs.getString("FORW_MAIL");
			V_FORW_MAIL_CC = rs.getString("FORW_MAIL_CC") == null ? "" : rs.getString("FORW_MAIL_CC");
		}

		
		if (V_TYPE.equals("REQ")) { //요청
			V_EMAIL = V_CFM_EMAIL;
			V_MAIL_TITLE = "[출하작업일정] " + V_REQ_DT_KOR + " " + V_S_BP_NM + " 작업일정 요청";
			V_MAIL_TEXT = " 에 접속하시어 표제 작업요청에 대한 출하 담당자들은 작업일정 확인 및 확정 부탁드립니다.";
		} else if (V_TYPE.equals("CFM")) { //확정
			V_EMAIL = V_FORW_MAIL;
			V_EMAIL_CC = V_FORW_MAIL_CC;
			V_MAIL_TITLE = "[출하작업일정] " + V_REQ_DT_KOR + " " + V_S_BP_NM + " 컨테이너 배차 요청";
			V_MAIL_TEXT = " 에 접속하시어 표제 작업요청에 따른 배차 및 컨테이너 정보 업로드 부탁드립니다.";
		} else {  //포워딩 확정
			V_EMAIL = V_CFM_EMAIL + "," + V_REQ_USR_MAIL;
			V_EMAIL_CC = "lsj@hsnetw.com";
			V_MAIL_TITLE = "[출하작업일정] " + V_REQ_DT_KOR + " " + V_S_BP_NM + " 배차 및 컨테이너 정보 안내";
			V_MAIL_TEXT = "";
		}
		
		if(V_MAIN_SERVER_YN.equals("N")) {
			V_EMAIL = "yjw@hsnetw.com";
			V_EMAIL_CC = "";
		} else {
			if (V_EMAIL_CC.equals("")) {
				V_EMAIL_CC = "yjw@hsnetw.com";
			} else {
				V_EMAIL_CC += ",yjw@hsnetw.com";
			}
			
			if (!V_TYPE.equals("REQ")) {
				V_EMAIL_CC += ",pjk84@kyung-il.co.kr";
			}
		}
		
		if(!V_EMAIL.equals("")) {
		
		String[] V_EMAIL_ARR = V_EMAIL.split(",");
		
		InternetAddress[] toAddr = new InternetAddress[V_EMAIL_ARR.length];
		
		boolean err = false; 
		for(int i = 0 ; i < V_EMAIL_ARR.length ; i ++){
			//올바른 메일 주소 형식인지 체크
			String regex = "^[a-z0-9A-Z._-]*@[a-z0-9A-Z]*.[a-zA-Z.]*$"; 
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
			String subject = V_MAIL_TITLE;
			
			String body = "";
			if (V_TYPE.equals("U2")) {
				body += "<head><style>table .mrp { border: 1px solid #444444;  border-collapse: collapse; font-family: '현대하모니 L';}table tr td.td_hd_text {border: 1px solid #444444 ; font-size:16px; font-weight:bold; text-align:center; font-family: '현대하모니 L';}table tr td.td_text {border: 1px  solid #444444; font-size:14px; font-family: '현대하모니 L';}table tr td.td_num {border: 1px solid #444444 ; font-size:14px; text-align:right; font-family: '현대하모니 L';}table tr td.td_num_red {border: 1px solid #444444 ; font-size:14px; text-align:right; color:white; background-color: red; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_num_green {border: 1px solid #444444 ; font-size:14px; text-align:right; background-color:#B7FA7F; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_num_yellow {border: 1px solid #444444 ; font-size:14px; text-align:right; background-color:yellow; font-family: '현대하모니 L'; font-weight: 'bold';}table tr td.td_percent {border: 1px solid #444444 ; font-size:14px; text-align:center; font-family: '현대하모니 L';}</style> </head> <html><div style=\"font-size:15px; font-family: '현대하모니 L'\"><div><span style='font-size: 14pt; font-weight: bold'> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> ) </span><br><br>";
				body += "<table class=\"mrp\"><tr><td class=\"td_hd_text\" width=\"150\">작업요청일</td><td class=\"td_hd_text\">요청자</td><td class=\"td_hd_text\">품목</td><td class=\"td_hd_text\" width=\"150\">고객사</td><td class=\"td_hd_text\" width=\"150\">포워딩</td><td class=\"td_hd_text\">컨테이너타입</td><td class=\"td_hd_text\" width=\"150\">작업시간</td><td class=\"td_hd_text\" width=\"150\">입차시간</td><td class=\"td_hd_text\" width=\"100\">차량정보</td><td class=\"td_hd_text\" width=\"100\">기사정보</td><td class=\"td_hd_text\" width=\"100\">컨테이너번호</td><td class=\"td_hd_text\" width=\"100\">씰넘버</td></tr><tr><td class=\"td_hd_text\" width=\"150\">" 
						+ V_REQ_DT + "</td><td class=\"td_hd_text\">" + V_REQ_USR_NM + "</td><td class=\"td_hd_text\">" + V_ITEM_TYPE_NM + "</td><td class=\"td_hd_text\" width=\"150\">"
						+ V_S_BP_NM + "</td><td class=\"td_hd_text\" width=\"150\">" + V_FORW_BP_NM + "</td><td class=\"td_hd_text\">" + V_CONT_TYPE + "</td><td class=\"td_hd_text\" width=\"150\">" + V_WK_TIME 
						+ "</td><td class=\"td_hd_text\" width=\"150\">" + V_ENTER_TIME + "</td><td class=\"td_hd_text\" width=\"100\">" + V_CAR + "</td><td class=\"td_hd_text\" width=\"100\">" + V_CAR_USR + "</td><td class=\"td_hd_text\" width=\"100\">" 
						+ V_CONT_NO + "</td><td class=\"td_hd_text\" width=\"100\">" + V_SEAL_NO + "</td></tr></table>";
				body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span></div></div></html>";
			} else {
				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> )" + V_MAIL_TEXT + "</SPAN>";
				body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
			}
			
			if(V_MAIN_SERVER_YN.equals("N")) {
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
			
			
		}
		else{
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


