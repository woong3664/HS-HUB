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
<%@ page import="java.nio.file.Path"%>
<%@ page import="java.nio.file.Paths"%>
<%@ page import="java.nio.file.Files"%>
<%@ page import="java.nio.file.LinkOption"%>

<%
	ResultSet rs = null;
	CallableStatement cs = null;
	JSONObject jsonObject = new JSONObject();
	JSONArray jsonArray = new JSONArray();
	JSONObject subObject = null;
	try {
		String V_TYPE = request.getParameter("V_TYPE") == null ? "" : request.getParameter("V_TYPE");
		String V_COMP_ID = request.getParameter("V_COMP_ID") == null ? "" : request.getParameter("V_COMP_ID");
		String V_USR_ID = request.getParameter("V_USR_ID") == null ? "" : request.getParameter("V_USR_ID");
		String V_GLOBIS_YN = request.getParameter("V_GLOBIS_YN") == null ? "" : request.getParameter("V_GLOBIS_YN");
		String V_FILE_NAME2 = request.getParameter("V_FILE_NAME") == null ? "" : request.getParameter("V_FILE_NAME");
		String V_FILE_IN_SYSTEM_NM2 = request.getParameter("V_FILE_IN_SYSTEM_NM") == null ? "" : request.getParameter("V_FILE_IN_SYSTEM_NM");
		String V_BILL_DT = request.getParameter("V_BILL_DT") == null || request.getParameter("V_BILL_DT").equals("") ? "" : request.getParameter("V_BILL_DT").toString().substring(0, 10);

		/* 파일업로드 */
		if (V_TYPE.equals("I")) {
			if (FileUpload.isMultipartContent(request)) {
				DiskFileUpload fileUpload = new DiskFileUpload();
				//서버용
				fileUpload.setRepositoryPath("/");
				//로컬용
				//fileUpload.setRepositoryPath("D:\\");
				fileUpload.setSizeMax(100 * 1024 * 1024);
				fileUpload.setSizeThreshold(1024 * 50);
				List items = fileUpload.parseRequest(request);
				Iterator iterator = items.iterator();

				String V_FILE_NAME = "";
				String V_FILE_IN_SYSTEM_NM = "";

				while (iterator.hasNext()) {
					FileItem item = (FileItem) iterator.next();
					if (!item.isFormField() && item.getSize() > 0) {

						int pos = item.getName().lastIndexOf(".");
						String ext = item.getName().substring(pos);

						long curr = System.currentTimeMillis(); // 또는 System.nanoTime();
						SimpleDateFormat sdf2 = new SimpleDateFormat("yyyyMMdd_HHmmssSSS");
						String time = sdf2.format(new Date(curr));
						V_FILE_NAME = item.getName();
						V_FILE_IN_SYSTEM_NM = "S_EX_FNS_" + time + ext;

						//로컬용
						File file = new File("C:\\TEST\\" + V_FILE_IN_SYSTEM_NM);

						//서버용
						//File file = new File("/data/S_EX_FNS/" + V_FILE_IN_SYSTEM_NM);

						request.setAttribute("file", file);
						item.write(file);
						item.delete();

						FileInputStream fis = new FileInputStream(file);
						XSSFWorkbook workbook = new XSSFWorkbook(fis);
						int rowindex = 0;
						int columnindex = 0;

						XSSFSheet sheet = workbook.getSheetAt(0);
						int rows = sheet.getPhysicalNumberOfRows();

						for (rowindex = 3; rowindex < rows; rowindex++) {
							//행을읽는다
							XSSFRow row = sheet.getRow(rowindex);
							
							String V_COMP_ID = "";
							String V_TYPE = "";
							String V_BILL_DT = "";
							String V_SALE_TYPE_NM = "";
							String V_BP_NM = "";
							String V_ITEM_CD = "";
							String V_DN_QTY = "";
							String V_DN_PRC = "";
							String V_DN_AMT = "";
							String V_PAY_METH_NM = "";
							String V_TO_SALES_GRP_NM = "";
							String V_VAT_TYPE = "";
							String V_REMARK = "";
							String V_DN_NO = "";
							String V_DN_SEQ = "";
							String V_IN_TERMS_NM = "";
							String V_CUR = "";
							String V_XCHG_RT = "";
							String V_VAT_INC = "";
							String V_DN_ISSUE_DT = "";
							String V_TAX_CD = "";
							String V_CFM_YN = "";
							String V_COST_CD = "";
							String V_VAT_AMT = "";
							String V_VAT_RATE = "";
							String V_BILL_LOC_AMT = "";
							String V_PAY_DUR = "";
                            
							if (row != null) {
								//셀의 수
								int cells = row.getPhysicalNumberOfCells();
								subObject = new JSONObject();
								
								for (columnindex = 0; columnindex <= 20; columnindex++) {
									//셀값을 읽는다s
									XSSFCell cell = row.getCell(columnindex);
									String value = "";
									
									//셀이 빈값일경우를 위한 널체크
									if (cell == null) {
										continue;
									} else {
										//타입별로 내용 읽기
										switch (cell.getCellType()) {
											case XSSFCell.CELL_TYPE_NUMERIC:
												if (DateUtil.isCellDateFormatted(cell)) {
													Date date = cell.getDateCellValue();
													value = new SimpleDateFormat("yyyy-MM-dd").format(date);
												} else {
													cell.setCellType(XSSFCell.CELL_TYPE_STRING);
													value = cell.getStringCellValue();
												}
												break;
											case XSSFCell.CELL_TYPE_STRING:
												value = cell.getStringCellValue();
												break;
										}

										switch (columnindex) {
											case 1: // 인보이스번호
												subObject.put("SALE_TYPE_NM", value);
												V_SALE_TYPE_NM = value;
												break;
											case 2: // 환율
												subObject.put("BP_NM", value);
												V_BP_NM = value;
												break;
												
											case 4:
												subObject.put("ITEM_CD", value);
												V_ITEM_CD = value;
												break;
											
											case 6:
												subObject.put("DN_QTY", value);
												V_DN_QTY = value;
												break;
												
											case 8:
												subObject.put("DN_PRC", value);
												V_DN_PRC = value;
												break;

											case 9:
												subObject.put("DN_AMT", value);
												V_DN_AMT = value;
												break;
											
											case 12:
												subObject.put("IN_TERMS_NM", value);
												V_IN_TERMS_NM = value;
												break;
											
											case 13:
												subObject.put("PAY_DUR", value);
												V_PAY_DUR = value;
												break;
											
											case 14:
												subObject.put("V_PAY_METH_NM", value);
												V_PAY_METH_NM = value;
												break;
											
											case 15:
												subObject.put("TO_SALES_GRP_NM", value);
												V_TO_SALES_GRP_NM = value;
												break;
												
											case 16:
												subObject.put("VAT_TYPE", value);
												V_VAT_TYPE = value;
												break;
												
											case 17:
												subObject.put("VAT_RATE", value);
												V_VAT_RATE = value;
												break;
												
											case 18:
												subObject.put("REMARK", value);
												V_REMARK = value;
												break;
												
											case 19:
												subObject.put("DN_NO", value);
												V_DN_NO = value;
												break;
												
											case 20:
												subObject.put("DN_SEQ", value);
												V_DN_SEQ = value;
												break;
											default:
												break;
										}//switch end
									}
								}// for end
								
								String vat_yn = "N";

								if (V_TO_SALES_GRP_NM.equals("A")) {
									vat_yn = "Y";
								}

								int dn_qty = Integer.parseInt((V_DN_QTY.replaceAll(",", ""));
								int dn_prc = Integer.parseInt(V_DN_PRC.replaceAll(",", ""));
								int vat_rate = Integer.parseInt(V_VAT_RATE);
								int xch_rate = 1;
								
								// 1. 공급가액: 소수점 4자리 반올림
								int bill_amt = Math.round(dn_qty * dn_prc);

								// 2. 현지통화 공급가액: 환율 곱하고 반올림 (0자리)
								int bill_loc_amt = Math.round(bill_amt * xch_rate);

								// 3. VAT 금액: 소수점 없이 내림 처리
								int vat_amt = Math.floor(bill_loc_amt * vat_rate / 100);
								
								/*
								String bill_amt = (dn_qty * dn_prc).toFixed(4);
								String bill_loc_amt = Math.round((dn_qty * dn_prc).toFixed(4) * xch_rate);
								String vat_rate = V_VAT_RATE;
								String vat_amt = Math.floor(Math.round((dn_qty * dn_prc).toFixed(4) * xch_rate) * vat_rate / 100);
								*/
								
															
								/*
								String billDt = V_BILL_DT;
								String dnIssueDt = new Date();

								dnIssueDt = Ext.Date.add(billDt, Ext.Date.DAY, Number(V_PAY_DUR));
								if (dnIssueDt.getDate() <= 15) {
									dnIssueDt.setDate(15);
								} else {
									dnIssueDt = Ext.Date.getLastDateOfMonth(dnIssueDt);
								}
								*/
								String billDt = V_BILL_DT;
								Calendar cal = Calendar.getInstance();
								cal.add(Calendar.DATE, Integer.parseInt(V_PAY_DUR));
								if(cal.get(Calendar.DATE) <= 15){
									cal.set(Calendar.DAY_OF_MONTH, 15);
								}else{
									int lastDay = cal.getActualMaximum(Calendar.DAY_OF_MONTH);
									cal.set(Calendar.DAY_OF_MONTH, lastDay);
								}

								Date date = cal.getTime();
								SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
								String dnIssueDt = sdf.format(date);								
								cs = conn.prepareCall("call USP_S_B_BP_BILL_CLOSE_FILE_HSPF(?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?,?)");
								cs.setString(1, "HSN");
								cs.setString(2, "I");
								cs.setString(3, V_BILL_DT);
								cs.setString(4, V_SALE_TYPE_NM);
								cs.setString(5, V_BP_NM);
								cs.setString(6, V_ITEM_CD);
								cs.setString(7, String.valueOf(dn_qty));
								cs.setString(8, String.valueOf(dn_prc));
								cs.setString(9, bill_amt.toString());
								cs.setString(10, V_PAY_METH_NM);
								cs.setString(11, V_TO_SALES_GRP_NM);
								cs.setString(12, V_VAT_TYPE);
								cs.setString(13, V_REMARK);
								cs.setString(14, V_DN_NO);
								cs.setString(15, V_DN_SEQ);
								cs.setString(16, V_IN_TERMS_NM);
								cs.setString(17, "KRW");
								cs.setString(18, V_XCHG_RT);
								cs.setString(19, String.valueOf(vat_yn));
								cs.setString(20, dnIssueDt);
								cs.setString(21, "TX1");
								cs.setString(22, "N");
								cs.setString(23, "A109");
								cs.setString(24, String.valueOf(vat_amt));
								cs.setString(25, String.valueOf(bill_loc_amt));
								cs.setString(26, V_USR_ID);
								cs.registerOutParameter(27, com.tmax.tibero.TbTypes.CURSOR);
								cs.executeQuery();
								
								jsonArray.add(subObject);
							}
							jsonObject.put("resultList", jsonArray);
						}

					}
				}
			}
			jsonObject.put("success", true);
			jsonObject.put("resultList", jsonArray);

			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print(jsonObject);
			pw.flush();
			pw.close();

		} else if (V_TYPE.equals("CP")) {
			
			Path filePath = Paths.get("/data/S_BL_DOC/" + V_FILE_IN_SYSTEM_NM2);
		    Path filePathToMove = Paths.get("/data/apache-tomcat-8.0.52/webapps/ROOT/web/" + V_FILE_IN_SYSTEM_NM2);
		    boolean pathExists = Files.exists(filePath, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
		    boolean pathExistsToMove = Files.exists(filePathToMove, new LinkOption[] {LinkOption.NOFOLLOW_LINKS});
		    
		    if((pathExists == true) && (pathExistsToMove == false)) {
		    	Files.copy(filePath, filePathToMove);
		    }
			
			response.setContentType("text/plain; charset=UTF-8");
			PrintWriter pw = response.getWriter();
			pw.print("success");
			pw.flush();
			pw.close();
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
	}
%>