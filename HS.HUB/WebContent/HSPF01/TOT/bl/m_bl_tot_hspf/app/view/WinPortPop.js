Ext.define('M_BL_TOT_HSPF.view.WinPortPop', {
	extend : 'Ext.window.Window',
	alias : 'widget.winportpop',

	requires: [
        'M_BL_TOT_HSPF.view.WinPortPopViewModel',
        'Ext.form.FieldSet',
        'Ext.form.field.Date',
        'Ext.grid.Panel',
        'Ext.view.Table',
        'Ext.grid.column.RowNumberer',
        'Ext.grid.column.Date',
        'Ext.grid.column.Number',
        'Ext.form.field.Number',
        'Ext.selection.CheckboxModel',
        'Ext.grid.plugin.Exporter',
        'Ext.grid.plugin.RowEditing',
        'Ext.button.Button'
    ],

	viewModel : {
		type : 'winportpop'
	},
	height : 500,
	width : 600,
	title : '■ 선적항',
	modal : true,
	layout : {
		type : 'vbox',
		align : 'stretch'
	},
	items : [ {
		flex : 1,
		xtype : 'gridpanel',
		title : 'My Grid Panel',
		id : 'portGrid',
		style : 'border: 1px solid lightgray; padding: 5px;',
		tbar : [ {
			id : 'w_portAddBtn',
			text : '',
			margin : '0 3 0 0',
			glyph : 'xf055@FontAwesome',
			iconCls : 'grid-add-btn',
		}, {
			id : 'w_portDelBtn',
			text : '',
			margin : '0 3 0 0',
			glyph : 'xf056@FontAwesome',
			iconCls : 'grid-del-btn',
			hidden : true
		}, {
			id : 'w_portSaveBtn',
			xtype : 'button',
			glyph : 'xf0c7@FontAwesome',
			iconCls : 'grid-save-btn',
			margin : '0 3 0 0',
		}, {
			xtype : 'container',
			flex : 1
		} ],

		store : 'PortStore',
		bodyBorder : false,
		header : false,
		columnLines : true,
		columns : [ {
			xtype : 'rownumberer',
			width : 40
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'V_TYPE',
			text : 'V_TYPE',
			hidden : true,
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'MAST_CD',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			text : '코드그룹',
			width : 100,
	        renderer: function(value, metaData, record, rowIndex, colIndex, store, view) {
	            if(Ext.data.StoreManager.lookup('storeMast').findRecord('DTL_CD',value) !== null)
	            {
	                return Ext.data.StoreManager.lookup('storeMast').findRecord('DTL_CD',value).get('DTL_NM');
	            }
	            return value;
	        },
	        editor: {
	    		xtype: 'combobox',
	    		displayField: 'DTL_NM',
	    		valueField: 'DTL_CD',
	    		editable: false,
	    		store: Ext.create('Ext.data.Store',{
	    			storeId: 'storeMast',
	    			data : [ {
						"DTL_CD" : "BA07",
						"DTL_NM" : "선적항"
					}, ]
	    		}),
	    		listConfig: {
	                itemTpl: [
	                    '<div>{DTL_NM}</div>'
	                ]
	            },
	    	}
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'DTL_CD',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			text : '코드',
			width : 100,
			editor: {
	        	xtype: 'textfield',
	        },
		}, {
			xtype : 'gridcolumn',
			dataIndex : 'DTL_NM',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			text : '코드명',
			width : 200,
			editor: {
	        	xtype: 'textfield',
	        },
		}, {
			xtype : 'numbercolumn',
			dataIndex : 'PRINT_SEQ',
			style : 'text-align: center; font-weight: bold; color: #3367d6',
			align : 'end',
			text : '출력순서',
			width : 90,
			format : '0,000',
			editor : {
				xtype : 'numberfield',
				format : '0,000',
				align : 'right'
			},
		}, ],
		selModel : {
			selType : 'checkboxmodel',
			listeners : {
			},
			mode : 'MULTI'
		},
		plugins : [ {
			ptype : 'gridexporter'
		}, {
			ptype : 'cellediting',
			clicksToEdit : 1,
			listeners : {
				beforeedit: function (e, editor) {
					var rec = editor.record.data;
					var field = editor.field;
					
					if(rec.V_TYPE != 'I'){
						return false;
					}
			    	
			        return true;
			    },
			}
		}, {
	        ptype: 'clipboard',
	    }, ],
	} ]

});