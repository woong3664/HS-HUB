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
		String V_C_PRNT_NO = request.getParameter("V_C_PRNT_NO") == null ? "" : request.getParameter("V_C_PRNT_NO");
		String V_MAIN_SERVER_YN = request.getParameter("V_MAIN_SERVER_YN") == null ? "" : request.getParameter("V_MAIN_SERVER_YN");
		String V_BC_NO = request.getParameter("V_BC_NO") == null ? "" : request.getParameter("V_BC_NO");
		String V_VT_ACCT_NO = request.getParameter("V_VT_ACCT_NO") == null ? "" : request.getParameter("V_VT_ACCT_NO");
		String V_BANK_DT = request.getParameter("V_BANK_DT") == null || request.getParameter("V_BANK_DT").equals("") ? "" : request.getParameter("V_BANK_DT").toString();
		String V_IN_AMT = request.getParameter("V_IN_AMT") == null ? "" : request.getParameter("V_IN_AMT");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		
		String[] V_C_PRNT_NO_ARR = V_C_PRNT_NO.split(",");
		String V_CUST_NO = "";
		String V_CUST_SEQ = "";
		String V_DLV_HOPE_DT = "";
		String V_EMAIL = "msk@hsnetw.com,yjw@hsnetw.com";
		
		if(V_S_BP_CD.equals("04927")) {
			V_EMAIL += ",youna1235@hsnetw.com";
		}
		
		String sql = "";
		for(int i = 0; i < V_C_PRNT_NO_ARR.length; i++) {
			sql = "";
			sql += " SELECT B.CUST_NO,B.CUST_SEQ,TO_CHAR(B.DLV_HOPE_DT,'YYYY-MM-DD') DLV_HOPE_DT,B.ITEM_CD "; 
			sql += " FROM S_CUST_BF_PRNT_TOT_HSPF A ";
			sql += " LEFT OUTER JOIN S_CUST_SO_HSPF B ";
			sql += " ON A.COMP_ID = B.COMP_ID ";
			sql += " AND A.CUST_NO = B.CUST_NO ";
			sql += " AND A.CUST_SEQ = B.CUST_SEQ ";
			sql += " WHERE A.C_PRNT_NO = '" + V_C_PRNT_NO_ARR[i] + "' "; 
			sql += " AND A.COMP_ID='HSN' ";
	
			rs = stmt.executeQuery(sql);
	
			while (rs.next()) {
				V_CUST_NO += rs.getString("CUST_NO") + ",";
				V_CUST_SEQ += rs.getString("CUST_SEQ") + ",";
				V_DLV_HOPE_DT += rs.getString("DLV_HOPE_DT") + ",";
				if(!V_EMAIL.contains("youna1235@hsnetw.com") && V_S_BP_CD.equals("02215") && rs.getString("ITEM_CD").equals("B0118018")) {
					V_EMAIL += ",youna1235@hsnetw.com";
				}
			}
		}
		
		String[] V_CUST_NO_ARR = V_CUST_NO.split(",");
		String[] V_CUST_SEQ_ARR = V_CUST_SEQ.split(",");
		String[] V_DLV_HOPE_DT_ARR = V_DLV_HOPE_DT.split(",");
		
		if(V_MAIN_SERVER_YN.equals("N")) {
			V_EMAIL = "yjw@hsnetw.com";
		}
		
		String[] V_EMAIL_ARR = V_EMAIL.split(",");
		
		InternetAddress[] toAddr = new InternetAddress[V_EMAIL_ARR.length];
		
		boolean err = false; 
		for(int i = 0 ; i < V_EMAIL_ARR.length ; i ++){
			//올바른 메일 주소 형식인지 체크
			String regex = "^[_a-z0-9-]+(.[_a-z0-9-]+)*@(?:\\w+\\.)+\\w+$"; 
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


			String subject = V_S_BP_NM + " 선수금 입금";
			//subject = "테스트 메일입니다. 실제 발주X, 메일 내용 형식만 확인요망" ;
			String body = "";
			body += "<SPAN style=\"FONT-SIZE: 14pt\"> 화승HUB( <a href='http://hspf.hsnetw.com'>http://hspf.hsnetw.com</a> )에 접속하시어 하기 발주건에 대해 출고 진행 해주시기 바랍니다.</SPAN>";
			body += "<br><br>";
			for(int i = 0; i < V_CUST_NO_ARR.length; i ++) {
				body += "<br><SPAN style=\"FONT-SIZE: 14pt\">" + (i+1) + ". 주문번호 :  "  + V_CUST_NO_ARR[i] + ", 순번:  "  + V_CUST_SEQ_ARR[i] + ", 거래처명:  "  + V_S_BP_NM + ", 납품요청일:  " + V_DLV_HOPE_DT_ARR[i] + " </SPAN>";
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

//	 		mimeMessage.setSubject(subject); //제목셋팅 
			mimeMessage.setSubject(MimeUtility.encodeText(subject, "UTF-8", "B")); //제목셋팅 
			mimeMessage.setContent(multipart);
			Transport.send(mimeMessage); //javax.mail.Transport.send() 이용
			
			String[] V_BC_NO_ARR = V_BC_NO.split(",");
			String[] V_BANK_DT_ARR = V_BANK_DT.split(",");
			String[] V_IN_AMT_ARR = V_IN_AMT.split(",");
			
			for(int i = 0; i < V_BC_NO_ARR.length; i++) {
			
			boolean flag = true;
			
			sql = "";
			sql += " SELECT A.BC_NO "; 
			sql += " FROM S_CUST_IN_AMT_MAIL_HSPF A ";
			sql += " WHERE A.BC_NO = '" + V_BC_NO_ARR[i] + "' "; 
			sql += " AND A.COMP_ID='HSN' ";
	
			rs = stmt.executeQuery(sql);
	
			while (rs.next()) {
				flag = false;
			}
			
			if(flag) {
				sql = ""; 
				sql += " INSERT INTO S_CUST_IN_AMT_MAIL_HSPF VALUES ";
				sql += " ('HSN',?,?,?,?,?,?,SYSDATE,?,SYSDATE) ";
	
				pstmt = conn.prepareStatement(sql);
				pstmt.setString(1, V_BC_NO_ARR[i]);
				pstmt.setString(2, V_S_BP_CD);
				pstmt.setString(3, V_VT_ACCT_NO);
				pstmt.setString(4, V_BANK_DT_ARR[i]);
				pstmt.setString(5, V_IN_AMT_ARR[i]);
				pstmt.setString(6, V_USR_ID);
				pstmt.setString(7, V_USR_ID);
				rs = pstmt.executeQuery();
			}
			
			}
			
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


