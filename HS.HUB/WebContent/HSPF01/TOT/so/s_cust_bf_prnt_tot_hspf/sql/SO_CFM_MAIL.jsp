<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>

<%@page import="java.nio.file.Files"%>
<%@page import="java.nio.file.Paths"%>
<%@page import="javax.activation.DataHandler"%>
<%@page import="javax.activation.FileDataSource"%>
<%@page import="javax.mail.internet.MimeUtility"%>
	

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

<%@ page import="java.nio.file.Path"%>
<%@ page import="java.io.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.lang.*"%>
<%@page import="org.apache.commons.fileupload.FileItem"%>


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

		String V_S_BP_CD = request.getParameter("V_S_BP_CD") == null ? "" : request.getParameter("V_S_BP_CD");
		String V_S_BP_NM = request.getParameter("V_S_BP_NM") == null ? "" : request.getParameter("V_S_BP_NM");
		String V_ITEM_NM = request.getParameter("V_ITEM_NM") == null ? "" : request.getParameter("V_ITEM_NM");
		String V_CUST_NO = request.getParameter("V_CUST_NO") == null ? "" : request.getParameter("V_CUST_NO");
		String V_CUST_SEQ = request.getParameter("V_CUST_SEQ") == null ? "" : request.getParameter("V_CUST_SEQ");
		String V_DLV_HOPE_DT = request.getParameter("V_DLV_HOPE_DT") == null ? "" : request.getParameter("V_DLV_HOPE_DT");
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_URL = "";
		String V_C_PRNT_NO = "";
		String savePath = "";
		String filename = "";
		
		String[] V_ITEM_NM_ARR = V_ITEM_NM.split(",");
		String[] V_CUST_NO_ARR = V_CUST_NO.split(",");
		String[] V_CUST_SEQ_ARR = V_CUST_SEQ.split(",");
		String[] V_DLV_HOPE_DT_ARR = V_DLV_HOPE_DT.split(",");
		String V_EMAIL = "";
		
		if(V_TYPE.equals("I")) {
			String sql = ""; 
			sql += " SELECT C_PRNT_NO "; 
			sql += " FROM S_CUST_BF_PRNT_TOT_HSPF ";
			sql += " WHERE CUST_NO = '" + V_CUST_NO_ARR[0] + "' "; 
			sql += " AND COMP_ID='HSN' ";
			sql += " AND CUST_SEQ = '" + V_CUST_SEQ_ARR[0] + "' ";
		
			rs = stmt.executeQuery(sql);
		
			while (rs.next()) {
				V_C_PRNT_NO = rs.getString("C_PRNT_NO");
			}
			
			if(V_MAIN_SERVER_YN.equals("Y")) {
				V_URL = "https://aireport.hsnetw.com/aireport/on_server/S_CUST_BP_PRINT_TOT_HSPF.jsp?C_PRNT_NO=" + V_C_PRNT_NO;
			} else {
				V_URL = "https://aireport.hsnetw.com/aireport/on_server/S_CUST_BP_PRINT_TOT_HSPF_TEST.jsp?C_PRNT_NO=" + V_C_PRNT_NO;	
			}
			
			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));
	
			String newFileName = V_C_PRNT_NO+"_"+time;
			String cvtFileName = V_C_PRNT_NO+"_"+time;
			
			BufferedReader b_in = null;
			URL obj = new URL(V_URL + "&reportMode=PDF&clientURIEncoding=euc-kr&reportParams=pdfserversave:true,pdfEditable:true,savename:/data/apache/webapps/ROOT/aireport/tot_pdf/" + cvtFileName); // 호출할 url
			HttpURLConnection con = (HttpURLConnection) obj.openConnection();
			con.setRequestMethod("GET");
			b_in = new BufferedReader(new InputStreamReader(con.getInputStream(), "euc-kr"));
	
			savePath = "/data/tot_pdf/";
			filename = newFileName + ".pdf";
		}
		
		String sql = ""; 
		sql += " SELECT EMAIL "; 
		sql += " FROM Z_USR_INFO_HSPF ";
		sql += " WHERE BP_CD = '" + V_S_BP_CD + "' "; 
		sql += " AND COMP_ID='HSN' ";
		sql += " AND ROLE_CD='CUST' ";
	
		rs = stmt.executeQuery(sql);
	
		while (rs.next()) {
			V_EMAIL = rs.getString("EMAIL");
		}
		V_EMAIL += ",lsj@hsnetw.com,blair@hsnetw.com";
		
		if(V_S_BP_CD.equals("04927")) {
			V_EMAIL += ",youna1235@hsnetw.com";
		}
		
		for (int i = 0; i < V_ITEM_NM_ARR.length; i++) {
			if(!V_EMAIL.contains("youna1235@hsnetw.com") && V_S_BP_CD.equals("02215") && V_ITEM_NM_ARR[i].trim().equals("MX002")) {
				V_EMAIL += ",youna1235@hsnetw.com";
			}
		}
		
		if(V_S_BP_CD.equals("06831")) {
			V_EMAIL += ",es.lee@cnld.co.kr";
		}
		
		if(V_MAIN_SERVER_YN.equals("N")) {
			V_EMAIL = "yjw@hsnetw.com";
		}
		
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
// 			System.out.println("유효한 이메일입니다.");
			
			long time = System.currentTimeMillis();
			SimpleDateFormat dayTime = new SimpleDateFormat("yyyy-MM-dd");
			SimpleDateFormat dayTime2 = new SimpleDateFormat("yyyy-MM-dd HH:mm:ss");
			String today = dayTime.format(new Date(time));
			String now = dayTime2.format(new Date(time));

			

			boolean skip = false;
			String client = "";


			String subject = "";
			if(V_TYPE.equals("D")) {
				subject = "(주)화승네트웍스 - 거래명세서 삭제";
			} else {
				subject = "(주)화승네트웍스 - 거래명세서 생성";
			}
			//subject = "테스트 메일입니다. 실제 발주X, 메일 내용 형식만 확인요망" ;
			String body = "";
			if(V_TYPE.equals("D")) {
				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> )<br>하기 발주 품목 거래명세서가 삭제되었습니다. </SPAN>";
			} else {
				body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> )<br>첨부된 하기 발주 품목 거래명세서를 확인 해주시기 바랍니다</SPAN>";
			}
			body += "<br><br>";
			for(int i = 0; i < V_CUST_NO_ARR.length; i ++) {
				body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + (i+1) + ". 주문번호 :  "  + V_CUST_NO_ARR[i] + ", 품목명:  "  + V_ITEM_NM_ARR[i] + ", 납품요청일:  " + V_DLV_HOPE_DT_ARR[i] + " </SPAN>";
			}
			body += "<br><br><span style='color:red'>본 E-MAIL은 발신전용으로 수신이 불가합니다.</span>";
			
			//아웃룩
			String host = "smtp.office365.com";
			int port = 587;

			final String username = "rpa@hsnetw.com";
			final String password = "ghktmd10$*";

			Properties props = System.getProperties();
			props.put("mail.smtp.host", host);
			props.put("mail.smtp.port", port);
			props.put("mail.smtp.auth", "true");
			props.put("mail.smtp.ssl.enable", "false");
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

			BodyPart messageBodyPart = new MimeBodyPart();
			messageBodyPart.setContent(body, "text/html;charset=UTF-8");
			
			Multipart multipart = new MimeMultipart();
			multipart.addBodyPart(messageBodyPart);
			
			if(V_TYPE.equals("I")) {
				MimeBodyPart mbp2 = new MimeBodyPart();
				//	 		FileDataSource fds = new FileDataSource("\\\\123.142.124.170\\data\\apache\\webapps\\ROOT\\aireport\\tot_pdf\\"+filename); //파일 읽어오기
				FileDataSource fds = new FileDataSource(savePath + filename); //파일 읽어오기
				mbp2.setDataHandler(new DataHandler(fds)); //파일 첨부
				
				SimpleDateFormat sdFormat = new SimpleDateFormat("yyyyMMdd");
				Date nowDate = new Date();
				String tempDate = sdFormat.format(nowDate);
				
				// mbp2.setFileName(MimeUtility.encodeText(fds.getName(), "euc-kr","B"));
	 			mbp2.setFileName(MimeUtility.encodeText("화승네트웍스_거래명세서_" + tempDate + ".pdf", "euc-kr", "B"));
	 			//mbp2.setFileName("화승네트웍스_거래명세서_" + tempDate + ".pdf");
				multipart.addBodyPart(mbp2);
			}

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


