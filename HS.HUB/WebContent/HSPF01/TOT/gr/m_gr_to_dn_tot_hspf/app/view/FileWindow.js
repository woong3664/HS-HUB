Ext.define('M_GR_TO_DN_TOT_HSPF.view.FileWindow', {
	extend : 'Ext.window.Window',
	alias : 'widget.filewindow',

	requires: [
        'M_GR_TO_DN_TOT_HSPF.view.FileWindowViewModel',
        'Ext.container.Container',
        'Ext.form.Label',
        'Ext.form.FieldContainer',
        'Ext.form.field.File',
        'Ext.form.field.Date',
		'Ext.form.field.Text', 
        'Ext.button.Button'
    ],

	viewModel : {
		type : 'filewindow'
	},
	height : 500,
	width : 700,
	title : '■ 첨부파일',
	modal : true,
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	items : [ {
		xtype : 'form',
		width : 400,
		bodyPadding : 10,
		height: 100,
        maxHeight: 100,
        minHeight: 100,
		items : [ 
			{
			xtype : 'fieldcontainer',
            height: 35,
            maxHeight: 35,
            minHeight: 35,
            width: 1000,
			layout : {
				type : 'hbox',
				align : 'stretch'
			},
			items : [
				{
                    xtype: 'datefield',
                    id: 'W_FILE_DT_FR',
                    maxWidth: 230,
                    minWidth: 230,
                    width: 230,
                    fieldLabel: '조회기간',
                    labelWidth: 80,
                    name: 'search_field',
                    format: 'Y-m-d',
                    listeners : {
                        render : function(datefield) {
                        	var nows = new Date();
                        	nows.setMonth(nows.getMonth());
                            datefield.setValue(nows);
                        }	
                    },
                },
                {
                    xtype: 'datefield',
                    maxWidth: 160,
                    minWidth: 160,
                    style: '',
                    id: 'W_FILE_DT_TO',
                    width: 160,
                    fieldLabel: '~',
                    labelWidth: 10,
                    name: 'search_field',
                    format: 'Y-m-d',
                    listeners : {
                        render : function(datefield) {
                        	var nows = new Date();
                        	nows.setMonth(nows.getMonth());
                            datefield.setValue(nows);
                        }	
                    }
                },
				{
					xtype : 'textfield',
					fieldLabel : '업체코드',
					id : 'W_FILE_BP_CD',
					maxWidth : 150,
					minWidth : 150,
					width : 150,
					labelWidth : 60,
					margin: '0 0 0 30',
					name : 'search_field'
				}, {
					xtype : 'combobox',
					id : 'W_FILE_BP_NM',
					maxWidth : 200,
					minWidth : 200,
					width : 200,
					name : 'search_field',
					displayField : 'M_BP_NM',
					valueField : 'M_BP_CD',
					enableRegEx : true,
					minChars : 2,
					queryMode : 'local',
					store : 'WinMBpPopStore',
					emptyText : '(입력)',
					margin : '0 0 0 3',
					listeners : {
						change : function(field, newValue, oldValue, eOpts) {
							Ext.getCmp('W_FILE_BP_CD').setValue(newValue);
						},
						beforequery : function(record) {
							record.query = new RegExp(record.query, 'i');
							record.forceAll = true;
						}
					}
				}, {
                    xtype: 'button',
                    id: 'w_fileSelBtn',
                    margin: '0 3 0 10',
                    maxWidth: 60,
                    minWidth: 60,
                    width: 60,
                    text: '조회'
                }, ]
		}, 
		{
			xtype : 'fieldcontainer',
            height: 35,
            maxHeight: 35,
            minHeight: 35,
            width: 1000,
			layout : {
				type : 'hbox',
				align : 'stretch'
			},
			items : [
				{
                    xtype: 'datefield',
                    id: 'W_FILE_GR_DT',
                    maxWidth: 230,
                    minWidth: 230,
                    width: 230,
                    fieldLabel: '입고일자',
                    labelWidth: 80,
                    name: 'search_field',
                    format: 'Y-m-d',
                    listeners : {
                        render : function(datefield) {
                        	var nows = new Date();
                        	nows.setMonth(nows.getMonth());
                            datefield.setValue(nows);
                        }	
                    },
                },
				{
					xtype : 'filefield',
					name : 'file',
					id : 'fileName1',
					fieldLabel : '파일',
					labelWidth : 60,
					msgTarget : 'side',
					allowBlank : false,
					maxWidth: 510,
                    minWidth: 510,
                    width: 510,
					margin: '0 0 0 30',
					buttonText : '파일첨부',
					listeners : {
						afterrender : function(object) {
							//input type="file" 태그 속성중  multiple이라는 속성 추가
							object.fileInputEl.set({
								multiple : 'multiple'
							});
						},
						drop : {
							fn : 'drop',
							element : 'el'
						},
						dragstart : {
							fn : 'dragstart',
							element : 'el'
						},
						dragenter : {
							fn : 'dragenter',
							element : 'el'
						},
						dragover : {
							fn : 'dragover',
							element : 'el'
						},
						dragleave : {
							fn : 'dragleave',
							element : 'el'
						},
						dragexit : {
							fn : 'dragexit',
							element : 'el'
						},
						change : function(object, value, eOpts) {
							
							var form = this.up('form').getForm();
							if (form.isValid()) {
								var myGrid = Ext.getCmp('myGrid').getSelection()[0];
								var V_BP_CD = Ext.getCmp('W_FILE_BP_CD').getValue();
								var V_BP_NM = Ext.getCmp('W_FILE_BP_NM').rawValue;
								var V_GR_DT = Ext.Date.format(Ext.getCmp('W_FILE_GR_DT').getValue(), 'Y-m-d');
								var V_DT_FR = Ext.Date.format(Ext.getCmp('W_FILE_DT_FR').getValue(), 'Y-m-d');
								var V_DT_TO = Ext.Date.format(Ext.getCmp('W_FILE_DT_TO').getValue(), 'Y-m-d');
								var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
								var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
								
								V_BP_NM = V_BP_NM.replaceAll('#','%23');
								V_BP_NM = V_BP_NM.replaceAll('+','%2B');
								V_BP_NM = V_BP_NM.replaceAll('&','%26');
								V_BP_NM = V_BP_NM.replaceAll('%','%25');
								V_BP_NM = V_BP_NM.replaceAll(' ','%20');
								
								var params = 'V_TYPE=I&V_BP_CD=' + V_BP_CD + '&V_BP_NM=' + V_BP_NM + '&V_GR_DT=' + V_GR_DT + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;
								
								form.submit({
									url : 'sql/M_GR_FILE_INS_TOT_HSPF.jsp?' + params,
									waitMsg : 'Uploading your file...',

									success : function(fp, res) {
										var fileStore = Ext.getStore('FileStore');
										fileStore.removeAll();
										fileStore.load({
											params : {
												V_TYPE : 'S',
												V_COMP_ID : V_COMP_ID,
												V_BP_CD : V_BP_CD,
												V_DT_FR : V_DT_FR,
												V_DT_TO : V_DT_TO,
												V_USR_ID : V_USR_ID,
											},
											callback : function(records, operations, success) {
												Ext.toast({
													title : ' ',
													timeout : 1000,
													html : '파일첨부완료',
													style : 'text-align: center',
													align : 't',
													width : 130,
												});
											}
										});
										object.fileInputEl.set({
											multiple : 'multiple'
										});

									},
									failure : function(fp, o) {
										var fileStore = Ext.getStore('FileStore');
										fileStore.removeAll();
										fileStore.load({
											params : {
												V_TYPE : 'S',
												V_COMP_ID : V_COMP_ID,
												V_BP_CD : V_BP_CD,
												V_DT_FR : V_DT_FR,
												V_DT_TO : V_DT_TO,
												V_USR_ID : V_USR_ID,
											},
											callback : function(records, operations, success) {
												
												Ext.toast({
													
													title : ' ',
													timeout : 1000,
													html : '파일첨부실패',
													style : 'text-align: center',
													align : 'd',
													width : 130,
												});
											}
										});
										object.fileInputEl.set({
											multiple : 'multiple'
										});

									}

								});
							}
						}
					},
					drop : function(e) {
						var store = Ext.create('Ext.data.Store', {
							fields : [ 'name', 'size', 'file', 'status' ]
						});
						var myGrid = Ext.getCmp('myGrid').getSelection()[0];

						e.stopEvent();

						Ext.Array.forEach(Ext.Array.from(e.browserEvent.dataTransfer.files), function(file) {
							store.add({
								file : file,
								name : file.name,
								size : file.size,
								status : 'Ready'

							});
						});
						
						for (var i = 0; i < store.data.items.length; i++) {
							if (!(store.getData().getAt(i).data.status === "Uploaded")) {
								store.getData().getAt(i).data.status = "Uploading";
								store.getData().getAt(i).commit();

								var V_BP_CD = Ext.getCmp('W_FILE_BP_CD').getValue();
								var V_BP_NM = Ext.getCmp('W_FILE_BP_NM').getValue();
								var V_GR_DT = Ext.Date.format(Ext.getCmp('W_FILE_GR_DT').getValue(), 'Y-m-d');
								var V_DT_FR = Ext.Date.format(Ext.getCmp('W_FILE_DT_FR').getValue(), 'Y-m-d');
								var V_DT_TO = Ext.Date.format(Ext.getCmp('W_FILE_DT_TO').getValue(), 'Y-m-d');
								var V_COMP_ID = parent.Ext.getCmp('GCOMP_ID').getValue();
								var V_USR_ID = parent.Ext.getCmp('GUSER_ID').getValue();
								
								V_BP_NM = V_BP_NM.replaceAll('#','%23');
								V_BP_NM = V_BP_NM.replaceAll('+','%2B');
								V_BP_NM = V_BP_NM.replaceAll('&','%26');
								V_BP_NM = V_BP_NM.replaceAll('%','%25');
								V_BP_NM = V_BP_NM.replaceAll(' ','%20');
								
								var params = 'V_TYPE=I&V_BP_CD=' + V_BP_CD + '&V_BP_NM=' + V_BP_NM + '&V_GR_DT=' + V_GR_DT + '&V_COMP_ID=' + V_COMP_ID + '&V_USR_ID=' + V_USR_ID;

								var xhr = new XMLHttpRequest();
								var fd = new FormData();
								fd.append("serverTimeDiff", 0);
								xhr.open("POST", 'sql/M_GR_FILE_INS_TOT_HSPF.jsp?' + params, false);
								fd.append('index', i);
								fd.append('file', store.getData().getAt(i).data.file);
								xhr.setRequestHeader("serverTimeDiff", 0);

								xhr.send(fd);
							}
						}

						var fileStore = Ext.getStore('FileStore');
						fileStore.removeAll();
						fileStore.load({
							params : {
								V_TYPE : 'S',
								V_COMP_ID : V_COMP_ID,
								V_BP_CD : V_BP_CD,
								V_DT_FR : V_DT_FR,
								V_DT_TO : V_DT_TO,
								V_USR_ID : V_USR_ID,
							},
							callback : function(records, operations, success) {

								Ext.toast({
									title : ' ',
									timeout : 1000,
									html : '파일첨부완료',
									style : 'text-align: center',
									align : 't',
									width : 130,
								});
							}
						});

					},

					dragstart : function(e) {
						if (!e.browserEvent.dataTransfer || Ext.Array.from(e.browserEvent.dataTransfer.types).indexOf('Files') === -1) {
							return;
						}

						e.stopEvent();

						this.addCls('drag-over');
					},

					dragenter : function(e) {
						if (!e.browserEvent.dataTransfer || Ext.Array.from(e.browserEvent.dataTransfer.types).indexOf('Files') === -1) {
							return;
						}

						e.stopEvent();

						this.addCls('drag-over');
					},

					dragover : function(e) {
						if (!e.browserEvent.dataTransfer || Ext.Array.from(e.browserEvent.dataTransfer.types).indexOf('Files') === -1) {
							return;
						}

						e.stopEvent();

						this.addCls('drag-over');
					},

					dragleave : function(e) {
						var el = e.getTarget(), thisEl = this.getEl();

						e.stopEvent();

						if (el === thisEl.dom) {
							this.removeCls('drag-over');
							return;
						}

						while (el !== thisEl.dom && el && el.parentNode) {
							el = el.parentNode;
						}

						if (el !== thisEl.dom) {
							this.removeCls('drag-over');
						}
					},

					dragexit : function(e) {
						var el = e.getTarget(), thisEl = this.getEl();

						e.stopEvent();

						if (el === thisEl.dom) {
							this.removeCls('drag-over');
							return;
						}

						while (el !== thisEl.dom && el && el.parentNode) {
							el = el.parentNode;
						}

						if (el !== thisEl.dom) {
							this.removeCls('drag-over');
						}
					},
				}, ]
		}, ],
	}, {
		flex : 1,
		xtype : 'gridpanel',
		title : 'My Grid Panel',
		id : 'fileGrid',
		style : 'border: 1px solid lightgray; padding: 5px;',
		tbar : [ {
			id : 'fileDelBtn',
			text : '',
			margin : '0 3 0 -3',
			glyph : 'xf056@FontAwesome',
			iconCls : 'grid-del-btn',
		}, {
			xtype : 'label',
			flex : 1,
			dock : 'bottom',
			margin : '3 0 0 15',
			text : '※ 파일명을 더블클릭 하시면 다운로드가 시작됩니다.'
		}, {
			xtype : 'container',
			flex : 1
		}, {
			xtype : 'button',
			id : 'fileDownBtn',
			margin : '0 3 0 0',
			text : '선택항목내려받기',
			style : 'background-color: white; border: 0.5px solid #3367d6;',
			cls : 'blue-btn',
		}, ],

		store : 'FileStore',
		bodyBorder : false,
		header : false,
		columnLines : true,
		columns : [ {
			xtype : 'rownumberer',
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'V_TYPE',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			hidden : true
		}, {
			xtype : 'datecolumn',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			width : 100,
			align : 'center',
			dataIndex : 'GR_DT',
			text : '입고일',
			format : 'Y-m-d',
			filter : {
				type : 'date',
			},
			exportRenderer : function(value, metaData, record, rowIndex, colIndex, store, view) {
				return Ext.util.Format.date(value, 'Y-m-d')
			},
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'BP_CD',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '업체코드',
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'BP_NM',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '업체명',
			width : 300
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'SEQ',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '순번',
			width : 80
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'FILE_NAME',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '파일명',
			flex : 1
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'INSRT_DT',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '업로드일시',
			width : 160,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'FILE_IN_SYSTEM_NM',
			style : 'font-size: 12px; text-align: center; font-weight: bold;',
			text : '파일명(hidden)',
			hidden : true
		}, ],
		selModel : {
			selType : 'checkboxmodel',
			listeners : {
				select : function(rowmodel, record, index, eOpts) {
					record.set('V_TYPE', 'R');
				},
				deselect : function(rowmodel, record, index, eOpts) {
					record.set('V_TYPE', '');
				}
			},
			mode : 'MULTI'
		},
	} ]

});