/*
 * 소싱센터 검색조건
 *   코드 콤보는 HubUtil.codeStore 로 만든다(HUB_CODE_HSPF 만 참조).
 *
 *   '내 요청만' 체크박스와 '긴급도' 콤보는 뺐다.
 *     · 내 요청만 : 하단 그리드의 요청자 컬럼 필터로 대체한다(MyGrid 주석 참고).
 *     · 긴급도   : 업무에서 사용하지 않기로 했다.
 */
Ext.define('HUB_SOURCING.view.MySearchForm', {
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
                        fieldLabel: '접수일자',
                        labelWidth: 70,
                        width: 200,
                        format: 'Y-m-d',
                        listeners: {
                            render: function (f) {
                                // 기본 3개월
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
                        value: 'T',
                        store: HubUtil.codeStore('SRC_STAT', true)
                    }
                ]
            },
            {
                xtype: 'fieldcontainer',
                margin: '6 0 0 0',
                layout: { type: 'hbox', align: 'stretch' },
                items: [
                    {
                        xtype: 'combobox',
                        id: 'V_CAT_CD',
                        fieldLabel: '품목그룹',
                        labelWidth: 70,
                        width: 200,
                        editable: false,
                        displayField: 'DTL_NM',
                        valueField: 'DTL_CD',
                        value: 'T',
                        store: HubUtil.codeStore('SRC_CAT', true)
                    },
                    {
                        xtype: 'textfield',
                        id: 'V_KEYWORD',
                        margin: '0 0 0 24',
                        fieldLabel: '검색어',
                        labelWidth: 55,
                        width: 340,
                        emptyText: '요청번호 / 제목 / 품목명',
                        name: 'search_field'
                    }
                ]
            }
        ]
    }]
});
