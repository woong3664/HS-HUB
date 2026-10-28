/*
 * 승인관리 검색조건
 *   기본값은 '승인요청'(REQ) 이다. 승인관리 화면에 들어오는 목적이 미결 처리이므로
 *   전체가 아니라 대기 건이 먼저 보이게 한다.
 */
Ext.define('HUB_APPROVAL.view.MySearchForm', {
    extend: 'Ext.form.Panel',
    alias: 'widget.mysearchform',

    requires: [
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Text',
        'Ext.form.field.Date',
        'Ext.form.field.ComboBox'
    ],

    cls: 'hub-search',
    header: false,
    layout: 'auto',
    bodyPadding: 10,

    items: [{
        xtype: 'fieldset',
        title: '검색조건',
        layout: { type: 'vbox', align: 'stretch', padding: 6 },
        items: [
            {
                xtype: 'fieldcontainer',
                layout: { type: 'hbox', align: 'stretch' },
                items: [
                    {
                        xtype: 'datefield',
                        id: 'V_DT_FR',
                        fieldLabel: '요청일자',
                        labelWidth: 70,
                        width: 200,
                        format: 'Y-m-d',
                        listeners: {
                            render: function (f) {
                                f.setValue(Ext.Date.add(new Date(), Ext.Date.MONTH, -3));
                            }
                        }
                    },
                    {
                        xtype: 'datefield',
                        id: 'V_DT_TO',
                        fieldLabel: '~',
                        labelWidth: 14,
                        width: 150,
                        format: 'Y-m-d',
                        listeners: {
                            render: function (f) { f.setValue(new Date()); }
                        }
                    },
                    {
                        xtype: 'combobox',
                        id: 'V_STAT_CD',
                        margin: '0 0 0 24',
                        fieldLabel: '상태',
                        labelWidth: 50,
                        width: 200,
                        editable: false,
                        displayField: 'DTL_NM',
                        valueField: 'DTL_CD',
                        value: 'REQ',
                        store: HubUtil.codeStore('SRC_STAT', true)
                    },
                    {
                        xtype: 'textfield',
                        id: 'V_KEYWORD',
                        margin: '0 0 0 24',
                        fieldLabel: '검색어',
                        labelWidth: 55,
                        flex: 1,
                        minWidth: 220,
                        emptyText: '요청번호 / 제목 / 품목명',
                        name: 'search_field'
                    }
                ]
            }
        ]
    }]
});
