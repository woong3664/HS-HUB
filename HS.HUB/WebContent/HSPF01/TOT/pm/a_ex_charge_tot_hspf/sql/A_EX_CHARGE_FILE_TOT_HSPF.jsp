<%@ page language="java" contentType="text/html; charset=UTF-8"
	pageEncoding="UTF-8"%>
<%@page import="org.apache.commons.lang.StringUtils"%>
<%@page import="java.io.File"%>
<%@page import="org.apache.commons.fileupload.FileItem"%>
<%@page import="java.util.Iterator"%>
<%@page import="java.util.List"%>
<%@page import="java.text.SimpleDateFormat"%>
<%@page import="java.util.Date"%>
<%@page import="java.io.PrintWriter"%>
<%@page import="java.io.StringWriter"%>
<%@page import="org.json.simple.JSONArray"%>
<%@page import="org.json.simple.JSONValue"%>
<%@page import="net.sf.json.JSONObject"%>
<%@page import="org.apache.commons.fileupload.DiskFileUpload"%>
<%@page import="org.apache.commons.fileupload.FileUpload"%>
<%@ page import="java.io.*"%>
<%@ page import="java.text.*"%>
<%@ page import="java.lang.*"%>
<%@ page import="java.util.*"%>
<%@ page import="java.net.*"%>
<%@include file="/HSPF01/common/DB_Connection.jsp"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFCell"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFCellStyle"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFFont"%>
<%@page import="org.apache.poi.ss.usermodel.VerticalAlignment"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFRow"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFSheet"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFWorkbook"%>
<%@page import="org.apache.poi.xssf.usermodel.XSSFDataFormat"%>
<%@page import="org.apache.poi.ss.util.CellRangeAddress"%>
<%@page import="org.apache.poi.ss.usermodel.DateUtil"%>
<%@page import="org.apache.poi.ss.usermodel.HorizontalAlignment"%>
<%@page import="org.apache.poi.ss.usermodel.Font"%>
<%@page import="org.apache.poi.ss.usermodel.BorderStyle"%>
<%@page import="org.apache.poi.hssf.usermodel.*"%>
<%@page import="org.apache.poi.ss.usermodel.IndexedColors"%>
<%@ page import="java.nio.file.Path"%>
<%@ page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.Files"%>
<%@ page import="java.nio.file.LinkOption"%>
<%@ page import="java.util.Map.Entry"%>
<%@ include file="/HSPF01/common/DB_Connection_ERP_TEMP.jsp"%>

<%
	request.setCharacterEncoding("utf-8");
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;

	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID").toUpperCase();
		String V_FROM_DT = request.getParameter("V_FROM_DT") == null ? "" : request.getParameter("V_FROM_DT").substring(0, 10);
		String V_TO_DT = request.getParameter("V_TO_DT") == null ? "" : request.getParameter("V_TO_DT").substring(0, 10);
		String V_TITLE = request.getParameter("V_TITLE") == null ? "" : request.getParameter("V_TITLE");
		String V_FILE_NAME = request.getParameter("V_FILE_NAME") == null ? "" : request.getParameter("V_FILE_NAME");

		if (V_TYPE.equals("REPT")) {
			Map<String, String> ft40 = new HashMap<String, String>() {
				{
					put("00146", "0");
					put("00452", "0");
					put("00879", "0");
					put("01724", "0");
					put("02265", "0");
					put("02915", "0");
					put("02982", "0");
					put("03372", "0");
					put("03403", "0");
					put("05111", "0");
					put("07700", "0");
					put("00051", "0");
					put("00581", "0");
					put("08173", "0");
					put("0", "0");
				}
			};
			Map<String, String> ft20 = new HashMap<String, String>() {
				{
					put("00146", "0");
					put("00452", "0");
					put("00879", "0");
					put("01724", "0");
					put("02265", "0");
					put("02915", "0");
					put("02982", "0");
					put("03372", "0");
					put("03403", "0");
					put("05111", "0");
					put("07700", "0");
					put("00051", "0");
					put("00581", "0");
					put("08173", "0");
					put("0", "0");
				}
			};
			Map<String, Double> amt = new HashMap<String, Double>() {
				{
					put("00146", (double)0);
					put("00452", (double)0);
					put("00879", (double)0);
					put("01724", (double)0);
					put("02265", (double)0);
					put("02915", (double)0);
					put("02982", (double)0);
					put("03372", (double)0);
					put("03403", (double)0);
					put("05111", (double)0);
					put("07700", (double)0);
					put("00051", (double)0);
					put("00581", (double)0);
					put("08173", (double)0);
					put("0", (double)0);
				}
			};
			Map<String, String> bp_nm = new HashMap<String, String>() {
				{
					put("00146", "동양");
					put("00452", "서도상선");
					put("00879", "경일");
					put("01724", "쟈스");
					put("02265", "유아이");
					put("02915", "일양");
					put("02982", "하트로트");
					put("03372", "CJ");
					put("03403", "도암글로벌");
					put("05111", "동진");
					put("07700", "아이로지스");
					put("00051", "글로비스");
					put("00581", "제이비지");
					put("08173", "현대네비스");
					put("0", "기타");
				}
			};

			double tot_amt = 0;
			double tot_ft20 = 0;
			double tot_ft40 = 0;

			e_cs = e_conn.prepareCall("{call USP_A_EX_CHARGE_HSPF(?,?,?,?)}");
			e_cs.setString(1, "P");
			e_cs.setString(2, "NUM");
			e_cs.setString(3, V_FROM_DT);
			e_cs.setString(4, V_TO_DT);

			rs = e_cs.executeQuery();

			while (rs.next()) {
				amt.put(rs.getString("BP_CD"), Double.parseDouble(rs.getString("DR_LOC_AMT")));
				tot_amt = tot_amt + Double.parseDouble(rs.getString("DR_LOC_AMT"));
			}

			cs = conn.prepareCall("call USP_A_EX_CHARGE_HSPF(?,?,?,?,?,?)");
			cs.setString(1, V_COMP_ID);//V_COMP_ID
			cs.setString(2, V_TYPE);//V_TYPE
			cs.setString(3, "NUM");//V_CLASS
			cs.setString(4, V_FROM_DT);//V_FROM_DT
			cs.setString(5, V_TO_DT);//V_TO_DT
			cs.registerOutParameter(6, com.tmax.tibero.TbTypes.CURSOR);
			cs.executeQuery();

			rs = (ResultSet) cs.getObject(6);

			while (rs.next()) {
				ft40.put(rs.getString("BP_CD"), rs.getString("FT40_AMT"));
				ft20.put(rs.getString("BP_CD"), rs.getString("FT20_AMT"));
				tot_ft20 = tot_ft20 + Double.parseDouble(rs.getString("FT20_AMT"));
				tot_ft40 = tot_ft40 + Double.parseDouble(rs.getString("FT40_AMT"));
			}

			HSSFWorkbook wb = new HSSFWorkbook();
			HSSFSheet sheet = wb.createSheet("sheet");
			HSSFRow row = null;
			HSSFCell cell = null;
			HSSFCellStyle style = wb.createCellStyle();
			style.setAlignment(HSSFCellStyle.ALIGN_CENTER);
			style.setVerticalAlignment(HSSFCellStyle.VERTICAL_CENTER);
			Font font = wb.createFont();
			font.setBoldweight(Font.BOLDWEIGHT_BOLD);
			font.setFontHeight((short) 400);
			font.setFontName("맑은 고딕");
			style.setFont(font);

			HSSFCellStyle style1 = wb.createCellStyle();
			style1.setAlignment(HSSFCellStyle.ALIGN_CENTER);
			style1.setVerticalAlignment(HSSFCellStyle.VERTICAL_CENTER);
			Font font1 = wb.createFont();
			font1.setBoldweight(Font.BOLDWEIGHT_BOLD);
			font1.setFontHeight((short) 250);
			font1.setFontName("맑은 고딕");
			style1.setFont(font1);
			style1.setBorderBottom(HSSFCellStyle.BORDER_THIN);
			style1.setBorderRight(HSSFCellStyle.BORDER_THIN);
			style1.setBorderLeft(HSSFCellStyle.BORDER_MEDIUM);
			style1.setBorderTop(HSSFCellStyle.BORDER_MEDIUM);
			style1.setFillForegroundColor(IndexedColors.GREY_25_PERCENT.getIndex());
			style1.setFillPattern(HSSFCellStyle.SOLID_FOREGROUND);

			HSSFCellStyle style2 = wb.createCellStyle();
			style2.setAlignment(HSSFCellStyle.ALIGN_CENTER);
			style2.setVerticalAlignment(HSSFCellStyle.VERTICAL_CENTER);
			Font font2 = wb.createFont();
			//font1.setBoldweight(Font.BOLDWEIGHT_BOLD);
			font2.setFontHeight((short) 230);
			font2.setFontName("맑은 고딕");
			style2.setFont(font2);
			style2.setBorderBottom(HSSFCellStyle.BORDER_THIN);
			style2.setBorderRight(HSSFCellStyle.BORDER_THIN);
			style2.setBorderLeft(HSSFCellStyle.BORDER_MEDIUM);
			style2.setBorderTop(HSSFCellStyle.BORDER_MEDIUM);
			//style2.setFillForegroundColor(IndexedColors.GREY_25_PERCENT.getIndex());
			//style2.setFillPattern(HSSFCellStyle.SOLID_FOREGROUND);

			HSSFCellStyle style3 = wb.createCellStyle();
			style3.setAlignment(HSSFCellStyle.ALIGN_CENTER);
			style3.setVerticalAlignment(HSSFCellStyle.VERTICAL_CENTER);
			Font font3 = wb.createFont();
			//font1.setBoldweight(Font.BOLDWEIGHT_BOLD);
			font3.setFontHeight((short) 230);
			font3.setFontName("맑은 고딕");
			style3.setFont(font3);
			style3.setBorderBottom(HSSFCellStyle.BORDER_THIN);
			style3.setBorderRight(HSSFCellStyle.BORDER_THIN);
			style3.setBorderLeft(HSSFCellStyle.BORDER_MEDIUM);
			style3.setBorderTop(HSSFCellStyle.BORDER_MEDIUM);
			style3.setFillForegroundColor(IndexedColors.CORAL.getIndex());
			style3.setFillPattern(HSSFCellStyle.SOLID_FOREGROUND);

			sheet.setColumnWidth(0, 4440);
			sheet.setColumnWidth(1, 4440);
			sheet.setColumnWidth(2, 4440);
			sheet.setColumnWidth(3, 4440);
			sheet.setColumnWidth(4, 4440);
			sheet.setColumnWidth(5, 4440);
			sheet.setColumnWidth(6, 4440);
			sheet.setColumnWidth(7, 4440);

			row = sheet.createRow((short) 0);
			row.setHeightInPoints(60);
			cell = row.createCell((short) 0);
			cell.setCellValue(V_TITLE);
			cell.setCellStyle(style);

			row = sheet.createRow((short) 1);
			row.setHeightInPoints(30);
			cell = row.createCell((short) 0);
			cell.setCellValue("구분");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 1);
			cell.setCellValue("업체명");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 2);
			cell.setCellValue("물동량");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 3);
			cell.setCellValue("물동량");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 4);
			cell.setCellValue("금액");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 5);
			cell.setCellValue("비중");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 6);
			cell.setCellValue("비중");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 7);
			cell.setCellValue("비고");
			cell.setCellStyle(style1);

			row = sheet.createRow((short) 2);
			row.setHeightInPoints(30);
			cell = row.createCell((short) 0);
			cell.setCellValue("구분");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 1);
			cell.setCellValue("업체명");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 2);
			cell.setCellValue("20FT");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 3);
			cell.setCellValue("40FT");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 4);
			cell.setCellValue("금액");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 5);
			cell.setCellValue("형태별");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 6);
			cell.setCellValue("전체");
			cell.setCellStyle(style1);
			cell = row.createCell((short) 7);
			cell.setCellValue("비고");
			cell.setCellStyle(style1);

			int j = 3;

			// Map.Entry 리스트 작성
			List<Entry<String, Double>> list_entries = new ArrayList<Entry<String, Double>>(amt.entrySet());

			// 비교함수 Comparator를 사용하여 내림 차순으로 정렬
			Collections.sort(list_entries, new Comparator<Entry<String, Double>>() {
				// compare로 값을 비교
				public int compare(Entry<String, Double> obj1, Entry<String, Double> obj2)
				{
					// 내림 차순으로 정렬
					return obj2.getValue().compareTo(obj1.getValue());
				}
			});

			//System.out.println("내림 차순 정렬");

			for (Entry<String, Double> entry : list_entries) {
				if (!entry.getKey().equals("0") && !entry.getKey().equals("00051")) {
					if (!ft20.get(entry.getKey()).equals("0") || !ft40.get(entry.getKey()).equals("0") || amt.get(entry.getKey()) > (double)0) {
						row = sheet.createRow((short) j);
						row.setHeightInPoints(40);
						cell = row.createCell((short) 0);
						cell.setCellValue("수출");
						cell.setCellStyle(style3);
						cell = row.createCell((short) 1);
						cell.setCellValue(bp_nm.get(entry.getKey()));
						cell.setCellStyle(style2);
						cell = row.createCell((short) 2);
						cell.setCellValue(ft20.get(entry.getKey()));
						cell.setCellStyle(style2);
						cell = row.createCell((short) 3);
						cell.setCellValue(ft40.get(entry.getKey()));
						cell.setCellStyle(style2);
						cell = row.createCell((short) 4);
						cell.setCellValue(String.format("%,d", (int) Math.round(amt.get(entry.getKey()))));
						cell.setCellStyle(style2);
						cell = row.createCell((short) 5);
						cell.setCellValue(String.format("%d", Math.round(amt.get(entry.getKey()) / tot_amt * 100)) + "%");
						cell.setCellStyle(style2);
						cell = row.createCell((short) 6);
						cell.setCellValue(String.format("%d", Math.round(amt.get(entry.getKey()) / tot_amt * 100)) + "%");
						cell.setCellStyle(style2);
						cell = row.createCell((short) 7);
						cell.setCellValue("");
						cell.setCellStyle(style2);
						j++;

						if (entry.getKey().equals("02982")) {
							row = sheet.createRow((short) j);
							row.setHeightInPoints(40);
							cell = row.createCell((short) 0);
							cell.setCellValue("수출");
							cell.setCellStyle(style3);
							cell = row.createCell((short) 1);
							cell.setCellValue(bp_nm.get("00051"));
							cell.setCellStyle(style2);
							cell = row.createCell((short) 2);
							cell.setCellValue(ft20.get("00051"));
							cell.setCellStyle(style2);
							cell = row.createCell((short) 3);
							cell.setCellValue(ft40.get("00051"));
							cell.setCellStyle(style2);
							cell = row.createCell((short) 4);
							cell.setCellValue(String.format("%,d", (int) Math.round(amt.get("00051"))));
							cell.setCellStyle(style2);
							cell = row.createCell((short) 5);
							cell.setCellValue(String.format("%d", Math.round(amt.get("00051") / tot_amt * 100)) + "%");
							cell.setCellStyle(style2);
							cell = row.createCell((short) 6);
							cell.setCellValue(String.format("%d", Math.round(amt.get("00051") / tot_amt * 100)) + "%");
							cell.setCellStyle(style2);
							cell = row.createCell((short) 7);
							cell.setCellValue("");
							cell.setCellStyle(style2);
							j++;
						}
					}
				}
			}

			row = sheet.createRow((short) j);
			row.setHeightInPoints(40);
			cell = row.createCell((short) 0);
			cell.setCellValue("수출");
			cell.setCellStyle(style3);
			cell = row.createCell((short) 1);
			cell.setCellValue(bp_nm.get("0"));
			cell.setCellStyle(style2);
			cell = row.createCell((short) 2);
			cell.setCellValue(ft20.get("0"));
			cell.setCellStyle(style2);
			cell = row.createCell((short) 3);
			cell.setCellValue(ft40.get("0"));
			cell.setCellStyle(style2);
			cell = row.createCell((short) 4);
			cell.setCellValue(String.format("%,d", (int) Math.round(amt.get("0"))));
			cell.setCellStyle(style2);
			cell = row.createCell((short) 5);
			cell.setCellValue(String.format("%d", Math.round(amt.get("0") / tot_amt * 100)) + "%");
			cell.setCellStyle(style2);
			cell = row.createCell((short) 6);
			cell.setCellValue(String.format("%d", Math.round(amt.get("0") / tot_amt * 100)) + "%");
			cell.setCellStyle(style2);
			cell = row.createCell((short) 7);
			cell.setCellValue("");
			cell.setCellStyle(style2);
			j++;

			row = sheet.createRow((short) j);
			row.setHeightInPoints(40);
			cell = row.createCell((short) 0);
			cell.setCellValue("수출");
			cell.setCellStyle(style3);
			cell = row.createCell((short) 1);
			cell.setCellValue("수출 소계");
			cell.setCellStyle(style3);
			cell = row.createCell((short) 2);
			cell.setCellValue(String.format("%,d", (int) Math.round(tot_ft20)));
			cell.setCellStyle(style3);
			cell = row.createCell((short) 3);
			cell.setCellValue(String.format("%,d", (int) Math.round(tot_ft40)));
			cell.setCellStyle(style3);
			cell = row.createCell((short) 4);
			cell.setCellValue(String.format("%,d", (int) Math.round(tot_amt)));
			cell.setCellStyle(style3);
			cell = row.createCell((short) 5);
			cell.setCellValue("100%");
			cell.setCellStyle(style3);
			cell = row.createCell((short) 6);
			cell.setCellValue("100%");
			cell.setCellStyle(style3);
			cell = row.createCell((short) 7);
			cell.setCellValue("");
			cell.setCellStyle(style3);

			//sheet.addMergedRegion(new CellRangeAddress(첫행, 마지막행, 첫열, 마지막열));
			sheet.addMergedRegion(new CellRangeAddress(0, 0, 0, 7));
			sheet.addMergedRegion(new CellRangeAddress(1, 2, 0, 0));
			sheet.addMergedRegion(new CellRangeAddress(1, 2, 1, 1));
			sheet.addMergedRegion(new CellRangeAddress(1, 2, 4, 4));
			sheet.addMergedRegion(new CellRangeAddress(1, 2, 7, 7));

			sheet.addMergedRegion(new CellRangeAddress(1, 1, 2, 3));
			sheet.addMergedRegion(new CellRangeAddress(1, 1, 5, 6));

			sheet.addMergedRegion(new CellRangeAddress(3, j, 0, 0));

			long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
			SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
			String time = sdf2.format(new Date(curr));
			String file_name = "포워딩점유율현황_" + time + ".xls";

			//로컬
			//FileOutputStream outFile = new FileOutputStream("D:\\TEST\\" + file_name);

			//서버
			FileOutputStream outFile = new FileOutputStream("/data/S_EX_FILE/" + file_name);

			wb.write(outFile);
			outFile.close();
			System.out.println("엑셀파일생성성공");

			jsonObject.put("success", true);
			jsonObject.put("resultList", file_name);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("D")) {

			//로컬
			//String savePath = "D:\\TEST\\";

			//서버
			String savePath = "/data/S_EX_FILE/";

			// 서버에 실제 저장된 파일명
			String filename = V_FILE_NAME;

			// 실제 내보낼 파일명
			String orgfilename = V_FILE_NAME;

			InputStream in = null;
			OutputStream os = null;
			File file = null;
			boolean skip = false;
			String client = "";

			//try {

			// 파일을 읽어 스트림에 담기
			try {
				file = new File(savePath, filename);
				in = new FileInputStream(file);
			} catch (FileNotFoundException fe) {
				skip = true;
			}

			client = request.getHeader("User-Agent");

			// 파일 다운로드 헤더 지정
			response.reset();
			response.setContentType("application/octet-stream");
			response.setHeader("Content-Description", "JSP Generated Data");

			if (!skip) {

				// IE
				if (client.indexOf("MSIE") != -1) {
					response.setHeader("Content-Disposition", "attachment; filename=" + new String(orgfilename.getBytes("KSC5601"), "ISO8859_1"));

				} else {
					// 한글 파일명 처리
					orgfilename = new String(orgfilename.getBytes("utf-8"), "iso-8859-1");

					response.setHeader("Content-Disposition", "attachment; filename=\"" + orgfilename + "\"");
					response.setHeader("Content-Type", "application/octet-stream; charset=utf-8");
				}

				response.setHeader("Content-Length", "" + file.length());

				out.clear();
				out = pageContext.pushBody();

				os = response.getOutputStream();
				byte b[] = new byte[(int) file.length()];
				int leng = 0;

				while ((leng = in.read(b)) > 0) {
					os.write(b, 0, leng);
				}
			}
			in.close();
			os.close();
			/* } finally {
				if (stmt != null) try {
					stmt.close();
				} catch (SQLException ex) {}
				if (conn != null) try {
					conn.close();
				} catch (SQLException ex) {}
			} */

			/*파일목록조회*/
		}
	} catch (Exception e) {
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
		if (e_conn != null) try {
			e_conn.close();
		} catch (SQLException ex) {}
	}
%>


