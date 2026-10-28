/*
 * 신규제품 승인 관리 검색조건
 *   상태 기본값은 롤별 미결 상태다(구매팀 SUB / 기술팀 RCV).
 *   MyController.onLaunch 가 defaultStat() 로 넣는다.
 */
Ext.define('HUB_NP_APPROVAL.view.MySearchForm', {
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
                        fieldLabel: '제출일자',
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
                        value: 'T',
                        store: HubUtil.codeStore('NP_STAT', true)
                    },
                    {
                        xtype: 'textfield',
                        id: 'V_KEYWORD',
                        margin: '0 0 0 24',
                        fieldLabel: '검색어',
                        labelWidth: 55,
                        flex: 1,
                        minWidth: 220,
                        emptyText: '제안번호 / 제품명 / 제조사 / 공급사',
                        name: 'search_field'
                    }
                ]
            }
        ]
    }]
});
