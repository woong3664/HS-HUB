/*
 * 신규 제품 제안 상세 + 접수/승인 판단 팝업
 *
 *   구매팀 : 접수대기(SUB) 건에 [접수] / [미접수]
 *   기술팀 : 기술검토(RCV) 건에 [승인] / [미승인]
 *   미접수/미승인 사유는 필수다. 공급사가 현황 화면에서 그대로 본다.
 */
Ext.define('HUB_NP_APPROVAL.view.WinDetail', {
    extend: 'Ext.window.Window',
    alias: 'widget.windetail',

    requires: [
        'Hub.NpFilePanel',
        'Ext.form.Panel',
        'Ext.form.FieldSet',
        'Ext.form.FieldContainer',
        'Ext.form.field.Display',
        'Ext.form.field.TextArea'
    ],

    cls: 'hub-win',
    title: '신규 제품 제안 상세',
    modal: true,
    width: 820,
    maxHeight: 740,
    layout: 'fit',
    scrollable: true,
    closeAction: 'destroy',

    config: {
        record: null
    },

    initComponent: function () {
        var me = this;
        var tech = HubUtil.isTech();

        me.items = [{
            xtype: 'form',
            bodyPadding: 14,
            scrollable: true,
            defaults: { labelWidth: 90 },
            items: [
                {
                    xtype: 'fieldset',
                    title: '제안 정보',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'NP_NO',   fieldLabel: '제안번호', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'STAT_NM', fieldLabel: '상태',     labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'BP_NM',  fieldLabel: '공급사',   labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'SUB_DT', fieldLabel: '제출일시', labelWidth: 60, flex: 1 }
                            ]
                        },
                        { xtype: 'displayfield', name: 'PROD_NM', fieldLabel: '제품명' },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'CAT_NM',   fieldLabel: '품목그룹',  labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'MODEL_NO', fieldLabel: '모델/규격', labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'MAKER',  fieldLabel: '제조사', labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'ORIGIN', fieldLabel: '원산지', labelWidth: 60, flex: 1 }
                            ]
                        },
                        {
                            xtype: 'fieldcontainer',
                            layout: { type: 'hbox', align: 'stretch' },
                            items: [
                                { xtype: 'displayfield', name: 'PRC_DISP', fieldLabel: '단가',     labelWidth: 90, width: 300 },
                                { xtype: 'displayfield', name: 'MOQ_DISP', fieldLabel: 'MOQ',      labelWidth: 60, width: 220 },
                                { xtype: 'displayfield', name: 'LT_DISP',  fieldLabel: '리드타임', labelWidth: 60, flex: 1 }
                            ]
                        }
                    ]
                },
                {
                    xtype: 'fieldset',
                    title: '제품 설명 / 적용 제안',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        { xtype: 'displayfield', name: 'PROD_DESC',  fieldLabel: '제품설명' },
                        { xtype: 'displayfield', name: 'APPLY_DESC', fieldLabel: '적용제안' },
                        { xtype: 'displayfield', name: 'REMARK',     fieldLabel: '비고' }
                    ]
                },
                {
                    /*
                     * 첨부서류. 판단 전에 MSDS / TDS / COA 를 내려받아 확인한다.
                     * 조회 전용이라 업로드 폼을 만들지 않으므로 이 폼 안에 두어도 된다.
                     */
                    xtype: 'hubnpfilepanel',
                    itemId: 'filePanel',
                    allowUpload: false,
                    gridHeight: 140
                },
                {
                    /* 1차 판단 결과. 기술팀이 판단할 때 구매팀이 남긴 의견을 같이 본다. */
                    xtype: 'fieldset',
                    itemId: 'rcvSet',
                    title: '1차 · 구매팀 접수',
                    hidden: true,
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        { xtype: 'displayfield', name: 'RCV_BY',      fieldLabel: '처리' },
                        { xtype: 'displayfield', name: 'RCV_COMMENT', fieldLabel: '의견' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    itemId: 'techSet',
                    title: '2차 · 기술팀 승인',
                    hidden: true,
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        { xtype: 'displayfield', name: 'TECH_BY',      fieldLabel: '처리' },
                        { xtype: 'displayfield', name: 'TECH_COMMENT', fieldLabel: '의견' }
                    ]
                },
                {
                    xtype: 'fieldset',
                    itemId: 'actionSet',
                    title: tech ? '승인 / 미승인' : '접수 / 미접수',
                    layout: { type: 'vbox', align: 'stretch' },
                    items: [
                        {
                            xtype: 'textarea',
                            name: 'V_COMMENT',
                            fieldLabel: '처리의견',
                            height: 90,
                            maxLength: 1000,
                            enforceMaxLength: true,
                            emptyText: tech
                                ? '미승인 시 사유는 필수입니다. 공급사와 구매팀에 그대로 전달됩니다.'
                                : '미접수 시 사유는 필수입니다. 공급사에 그대로 전달됩니다.'
                        }
                    ]
                }
            ]
        }];

        me.buttons = [
            {
                text: tech ? '승인' : '접수',
                itemId: 'winOkBtn',
                width: 100,
                cls: 'hub-btn-ok',
                handler: function (b) { b.up('window').doAction(tech ? 'APPROVE' : 'RECEIVE'); }
            },
            {
                text: tech ? '미승인' : '미접수',
                itemId: 'winNgBtn',
                width: 100,
                cls: 'hub-btn-danger',
                handler: function (b) { b.up('window').doAction(tech ? 'REJECT' : 'RETURN'); }
            },
            {
                text: '닫기',
                width: 90,
                handler: function (b) { b.up('window').close(); }
            }
        ];

        me.callParent(arguments);
    },

    afterRender: function () {
        var me = this;
        me.callParent(arguments);

        var rec = me.getRecord();
        if (!rec) { return; }

        var form = me.down('form');
        var enc = Ext.String.htmlEncode;
        var multi = function (v) { return enc(v || '').replace(/\n/g, '<br>'); };
        var withUnit = function (v, unit) {
            return (v === null || v === '' || v === undefined) ? '' : HubUtil.num(v) + (unit ? ' ' + enc(unit) : '');
        };
        var by = function (nm, dt) { return enc([nm || '', dt || ''].join(' ').trim()); };

        me.setTitle('신규 제품 제안 상세 - ' + rec.get('NP_NO'));

        var stat = rec.get('STAT_CD');
        var lt = rec.get('LEAD_TIME');

        form.getForm().setValues({
            NP_NO: rec.get('NP_NO'),
            STAT_NM: HubUtil.badge(rec.get('STAT_NM'), rec.get('STAT_CLS')),
            BP_NM: enc(rec.get('BP_NM') || ''),
            SUB_DT: rec.get('SUB_DT') || '',
            PROD_NM: enc(rec.get('PROD_NM') || ''),
            CAT_NM: enc(rec.get('CAT_NM') || ''),
            MODEL_NO: enc(rec.get('MODEL_NO') || ''),
            MAKER: enc(rec.get('MAKER') || ''),
            ORIGIN: enc(rec.get('ORIGIN') || ''),
            PRC_DISP: withUnit(rec.get('UNIT_PRC'), rec.get('CURR_CD')),
            MOQ_DISP: withUnit(rec.get('MOQ'), rec.get('UOM')),
            LT_DISP: (lt === null || lt === '' || lt === undefined) ? '' : lt + '일',
            PROD_DESC: multi(rec.get('PROD_DESC')),
            APPLY_DESC: multi(rec.get('APPLY_DESC')),
            REMARK: multi(rec.get('REMARK')),
            RCV_BY: (stat === 'RET' ? '미접수 · ' : '접수 · ') + by(rec.get('RCV_USR_NM'), rec.get('RCV_DT')),
            RCV_COMMENT: multi(rec.get('RCV_COMMENT')),
            TECH_BY: (stat === 'REJ' ? '미승인 · ' : '승인 · ') + by(rec.get('TECH_USR_NM'), rec.get('TECH_DT')),
            TECH_COMMENT: multi(rec.get('TECH_COMMENT'))
        });

        me.down('#filePanel').setNpNo(rec.get('NP_NO'));

        if (rec.get('RCV_DT')) { form.down('#rcvSet').show(); }
        if (rec.get('TECH_DT')) { form.down('#techSet').show(); }

        // 내 차례가 아니면 판단 경로를 없앤다.
        if (rec.get('MY_TURN_YN') !== 'Y') {
            form.down('#actionSet').hide();
            me.down('#winOkBtn').hide();
            me.down('#winNgBtn').hide();
        }
    },

    /* 처리 후 목록 갱신 콜백. 컨트롤러가 넣어준다. */
    onDone: Ext.emptyFn,

    doAction: function (type) {
        var me = this;
        var rec = me.getRecord();
        var form = me.down('form');
        var comment = (form.getForm().getValues().V_COMMENT || '').trim();

        var label = {
            RECEIVE: '접수', RETURN: '미접수', APPROVE: '승인', REJECT: '미승인'
        }[type];

        if ((type === 'RETURN' || type === 'REJECT') && comment.length === 0) {
            Ext.Msg.alert('확인', label + ' 사유를 입력하세요.');
            form.down('[name=V_COMMENT]').focus();
            return;
        }

        var confirm = '[' + rec.get('NP_NO') + '] 을(를) ' + label + ' 처리하시겠습니까?';
        if (type === 'RECEIVE') {
            confirm += '<br><span style="color:#74819a">접수하면 기술팀 승인 검토로 넘어갑니다.</span>';
        }

        HubUtil.action({
            url: 'sql/HUB_NP_APPROVAL.jsp',
            confirm: confirm,
            mask: me,
            params: {
                V_TYPE: type,
                V_NP_NO: rec.get('NP_NO'),
                V_COMMENT: comment,
                V_VER_TOKEN: rec.get('VER_TOKEN')
            },
            success: function () {
                me.onDone();
                me.close();
            }
        });
    }
});
