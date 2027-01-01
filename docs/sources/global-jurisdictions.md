# Global Jurisdiction Atlas: Payment Regulators & Instruments by Region

**Status:** Living catalog. Checked 2027-01-01.
**Needs:** open the cited primary source before relying on any row not marked `Read`.

Extends `verified-sources.md` § Layer 2 beyond the US and EEA. Regions appear in the operator's priority order: Costa Rica, Latin America, Europe, Asia, United States, then the rest. Every row is `[L2: Jurisdiction]` unless tagged otherwise. This is a map of where to look, not legal advice, and it never blocks work. A country missing from this file is `Unknown`, not "unregulated".

## How to read the Check column

| Mark | Meaning | How you may cite it |
|------|---------|---------------------|
| `Read` | The clause was read in the primary text on the check date | Grade A |
| `Extract` | Seen only as a search extract or secondary report | Grade C. Open the source first |
| `Portal` | The official site answered; the rule itself was not reviewed | Pointer only. Make no claim from it |
| `Manual` | The official site refuses or fails automated fetches | Pointer only. Open it in a browser |

## Questions to ask in every country

1. **Licence:** does the business hold, move or control other people's money, or only sell its own goods? Who is the licensed entity in each country?
2. **Safeguarding:** where do customer funds sit, and how are they segregated and reconciled?
3. **Authentication:** is strong or additional-factor authentication mandatory, and what is exempt?
4. **AML and sanctions:** which lists apply, who screens, and what originator and beneficiary data must travel with the payment?
5. **Data:** do localisation, card-storage or privacy rules limit what is stored and where?
6. **Consumer rules:** refunds, error resolution, surcharging, fee disclosure, recurring-payment consent.
7. **Domestic rails:** which local scheme do customers expect, and what are its finality, return and recurring rules?
8. **Resilience:** are there incident-reporting, outsourcing or operational-resilience duties?
9. **FX and tax:** are there exchange controls, repatriation rules, withholding or e-invoicing duties?

## Global baselines

| Body / instrument | Source | What to check | Check |
|---|---|---|---|
| FATF Recommendations | https://www.fatf-gafi.org/en/topics/fatf-recommendations.html | Risk-based AML/CFT; originator and beneficiary information on transfers | Manual |
| FATF increased-monitoring statement ("grey list") | https://www.fatf-gafi.org/en/countries/black-and-grey-lists.html | FATF **does not** call for enhanced due diligence on grey-listed jurisdictions and does not envisage de-risking; it calls for a risk-based approach. It **does** call for EDD on call-for-action jurisdictions. Separate national or EU law may still require more | Read, via a reproduced copy of the 30 Oct 2026 statement |
| UN Security Council Consolidated List | https://main.un.org/securitycouncil/content/un-sc-consolidated-list | Baseline list that national regimes build on | Manual |
| OFAC Framework for Compliance Commitments | https://ofac.treasury.gov/media/16331/download?inline | Five components: management commitment, risk assessment, internal controls, testing and auditing, training | Read |
| CPMI-IOSCO Principles for Financial Market Infrastructures | https://www.bis.org/cpmi/publ/d101.htm | Applies to systemically important systems, not ordinary merchants | Portal |
| ISO 20022 / Swift CBPR+ | https://www.swift.com/standards/iso-20022 | Unstructured postal addresses rejected from 14 Nov 2026; town and country needed in dedicated fields | Extract |

## Costa Rica (priority 1)

Card rules: Reglamento del Sistema de Tarjetas de Pago, edition 6, in force 18 Dec 2025 ("RSTP"). Bank-transfer rules: Reglamento del Sistema de Pagos, edition 24, in force 12 Dec 2025 ("RSP"). BCCR's 2020–2026 gazette index lists no later RSP amendment; reports of a June 2026 SINPE Móvil reform were not confirmed there.

| Topic | Source | What to check | Check |
|---|---|---|---|
| Fee caps | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Arts. 44–48 · [BCCR gazette index](https://www.bccr.fi.cr/content/dam/bccr/bccr-ingles/about-bccr/corporate-governance/official-gazette-record/official-gazette-bccr-2026.pdf), session 6358-2026 | Local interchange 1.00%; local acquiring 1.95%, or 1.50% for fuel, EV charging, tolls, ARESEP-regulated transport and charities; cross-border interchange 1.00%, acquiring 2.50%; terminal at most ₡14,000 a month. Confirmed from 1 Jan 2027. The Art. 47 exception says "interchange" inside the acquiring article; ask the acquirer how it applies the 1.50%. The acquiring cap is the **whole** fee: interchange, network cost and acquirer cost (Art. 2). Whether a separate gateway's fee counts is not stated | Read |
| Online card authentication | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Arts. 14–15 | Issuer must apply strong authentication to **every** card-not-present payment on a locally issued card, whatever the amount, using data not printed on the card. Exempt: recurring or frequent payments on a tokenised stored credential, started by the customer or by the merchant under a contract | Read |
| In-person authentication | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Arts. 2, 15, 27 | Online PIN or strong authentication above the quick-payment amount: ₡50,000, or USD 100 for other currencies. Splitting a sale to stay under it shifts the loss to the merchant | Read |
| Merchant data handling | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Arts. 33, 35 | Merchants may not ask customers to hand over the card, or its data, in order to view or capture it. Mail and telephone orders without strong authentication are prohibited. Online acquiring needs the applicable PCI requirements and EMVCo tokenisation; acquirers have until Dec 2027 for Art. 33 | Read |
| Capture, settlement, acceptance | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Arts. 16, 21, 22, 36, 38 | Submit within 30 calendar days of authorisation. Colón payments on local cards settle at BCCR; the merchant is credited within two hours of settlement. No discrimination by amount, product or device type. Daily transaction report and monthly cost report, free | Read |
| Disputes | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Arts. 25, 27 | Customer has 60 calendar days; resolution within 45 business days, 90 in exceptional cases. CVV use or a lost card cannot be held against the customer | Read |
| Fraud duties and refusals | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Arts. 20, 26, 27, 36, 37 | Issuers must monitor and be able to refuse suspicious payments. For claims needing no investigation, such as online payments the issuer did not strongly authenticate, the issuer returns the money within 5 business days, provisionally. The cost can pass to the merchant for split sales, non-compliant online acquiring or staff involvement. No refusal by amount, product or device type. Acquirers suspend at once on proven merchant fraud | Read |
| Registration of card providers | [RSTP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistemas-tarjetas-de-pago.pdf) Art. 39 · [Norma complementaria](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sistema-de-pagos/normas-sinpe/norma-complementaria-sistema-tarjetas-pago.pdf) § 5 | Brands, national issuers, co-issuers and acquirers register with BCCR, as do processors serving more than ten national issuers and gateways serving more than three national acquirers. Art. 39 (Dec 2025) is broader than the norm (Jul 2024): it covers card service providers in general, domiciled or not. Ask BCCR which applies to a smaller gateway | Read |
| Payment service providers (PSP) | [RSP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistema-pagos.pdf) Art. 7 | National legal entity, registered with SUGEF under Arts. 15 and 15 bis of Ley 7786 and authorised by BCCR. Must hold **100%** of third-party funds in its SINPE accounts at 18:00 every calendar day, publish the required "not a deposit" notice, and refuse customers in Art. 15 or 15 bis activities who are not registered | Read |
| SINPE Móvil | [RSP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistema-pagos.pdf) Arts. 86–96 | Real-time credit by phone number; one number maps to one account. SMS channel starts at ₡0, needs authorisation through an authenticated channel, and is capped at ₡100,000 a day. Guaranteed minimums free of commission: send ₡100,000 a day, receive ₡2,000,000 a month | Read |
| SINPE finality | [RSP](https://www.bccr.fi.cr/content/dam/bccr/bccr-espanol/sobre-bccr/gobierno-corporativo/reglamentos/reglamento-sistema-pagos.pdf) Arts. 2, 111–121, 128, 153–161 | **Credits** (SINPE Móvil, PIN, CCD) are irrevocable once the sending cycle closes: design a refund as a new outgoing payment. **Debits** (DTR, CDD) can be claimed back by the account holder as unauthorised within 30 calendar days; the only exception is a person debiting their own account with a certified digital signature | Read |
| Personal data, Ley 8968 | [SUTEL copy](https://www.sutel.go.cr/sites/default/files/normativas/ley_proteccion_de_la_persona_frente_al_tratamiento_de_sus_ley_8968.pdf) Arts. 5, 9, 14, 21, 31 | Informed consent; transfers need the holder's express, valid authorisation; sending data to databases in third countries without consent is a "very serious" offence. Databases kept for distribution or commercialisation register with PRODHAB. Later reforms not checked | Read |
| E-invoicing, version 4.4 | https://www.hacienda.go.cr/ | Payment method must be reported; code 06 for SINPE Móvil and 07 for digital platforms since 1 Sep 2025, per press. Official annex not opened | Extract |
| Virtual assets, Ley 10961 | https://tls.cr/en/noticias/registro-vasp-en-costa-rica/ | Adds Art. 15 quater to Ley 7786: SUGEF registration from 19 Sep 2026, which is not an operating licence. Sources conflict on whether the CONASSIF rules have been issued | Extract |
| Supervisor and regulator | https://www.sugef.fi.cr/ · https://www.prodhab.go.cr/ | Registers, circulars, contact points | Portal |

Banks, gateways and SINPE services: [`costa-rica-processors.md`](costa-rica-processors.md). Direct-debit rules by country (Costa Rica, Mexico, Brazil, EU, UK, India, US): [`PAYMENT_METHOD_SELECTION.md`](../guides/PAYMENT_METHOD_SELECTION.md) § 3.

**Design consequences:** use hosted card capture; store a tokenised credential with its contract for recurring charges; keep fee caps and the SMS limit as dated data; reconcile PSP funds against the 18:00 position daily; record the payer's SINPE reference, because a phone number is not a unique payment key.

## Latin America and the Caribbean (priority 2)

| Country | Regulator / instrument | Source | What to check | Check |
|---|---|---|---|---|
| Mexico | CNBV and Banxico card-network Disposiciones, replacing the 2014 rules | https://sidof.segob.gob.mx/notas/docFuente/5806331 | Interchange caps (Art. 56): credit 1.30% per operation and 1.00% over twelve months; other cards MXN 10.80 per operation and 0.30% over twelve months. From 1 Jul 2027 a transitional step allows 1.65% and MXN 12.80. Acquirers, aggregators, issuers and brands register with CNBV at least three months before starting (Art. 63) | Read |
| Mexico | Banxico | https://www.banxico.org.mx/marco-normativo/ | SPEI participation and rules | Manual |
| Mexico | CNBV | https://www.gob.mx/cnbv | Ley Fintech licence classes (IFPE) | Portal |
| Brazil | Res. BCB 494/2025 | https://www.normasbrasil.com.br/norma/resolucao-494-2025_483156.html | Payment institutions need authorisation **before** starting. Existing e-money issuers, postpaid issuers and acquirers had to apply 1–31 May 2026; late applicants may continue only 30 days past that window | Read, via a reproduced copy |
| Brazil | BCB Voto 128/2025, Pix participants | https://normativos.bcb.gov.br/Votos/BCB/2025128/Voto_do_BC_128_2025.pdf | Separate, earlier window for payment institutions that joined Pix after 30 Jun 2024: 1 Jan to 1 May 2026. This is the proposal put to the board; confirm the resulting resolution | Read |
| Brazil | Pix regulation, Res. BCB 1/2020, English text | https://www.bcb.gov.br/content/estabilidadefinanceira/pix/Pix_Regulation/Resolution_BCB_1.pdf | Scheduled Pix (Art. 8), Automatic Pix for recurring (Art. 11-Q onward), refunds (Art. 41). Check the Portuguese text for later amendments | Read |
| Brazil | Transaction limits and fraud returns | https://www.bcb.gov.br/en/financialstability/pix_en | R$15,000 limit for some institutions; MED 2.0 fraud returns | Extract |
| Brazil | Fórum Pix plenary, 26 Nov 2026 | https://www.bcb.gov.br/content/estabilidadefinanceira/pix/Forum_Pix_Plenaria/20261126-Forum_Pix.pdf | 2027 Pix roadmap | Portal |
| Colombia | Banco de la República, Circular DSP-465 (Bre-B) | https://www.banrep.gov.co/sites/default/files/reglamentacion/archivos/junta-directiva-boletin-29-2026.pdf | Version of 20 Nov 2026, in force on publication. Immediate transfers capped at 1,000 UVB each; payments start from a key (Llave) or QR code | Read |
| Chile | CMF, card operators | https://www.cmfchile.cl/cmf/prensa/Comunicados/114719:CMF-establece-nuevos-plazos-para-la-inscripcion-de-operadores-de-tarjetas-de-pago | Transitional operators under Chapter III.J.2 file in three steps: 31 Jan, 31 Mar and 31 May 2027 | Read (press release) |
| Chile | Central Bank Compendium, Chapter III.J | https://coleccion.bcentral.cl/documents/33528/115568/CapIIIJ2.pdf | Issuer, operator and sub-acquirer rules | Manual |
| Argentina | BCRA, Proveedores de Servicios de Pago, consolidated to 4 Dec 2026 | https://www.bcra.gob.ar/archivos/Pdfs/texord/t-snp-psp.pdf | Register before operating; covers payment accounts, acquiring, aggregation and wallets. Customer funds available at all times and 100% deposited in peso sight accounts at local institutions, with own funds kept separate (§ 4.1). Operational and fraud risk duties phase in to 1 Sep 2027 for account providers | Read |
| Argentina | BCRA exchange controls | https://www.bcra.gob.ar/en/ | Cross-border settlement limits | Portal |
| Peru | BCRP Circulars 0022-2025 (general), 0027-2022 (card agreements), 0024-2022 (interoperability) | https://www.bcrp.gob.pe/docs/Transparencia/Normas-Legales/Circulares/2025/circular-0022-2025-bcrp.pdf | General payment-system regulation, wallet and QR interoperability, card agreements. Site refuses automated fetches | Manual |
| Uruguay | BCU | https://www.bcu.gub.uy/Sistema-de-Pagos/Paginas/Normativa-del-Sistema-de-Pagos.aspx | E-money issuers and payment and collection providers register separately. Cash deposits and withdrawals above USD 10,000 reported to the UIAF | Extract |
| Ecuador | BCE, Sistema Auxiliar de Pagos | https://www.gob.ec/bce/tramites/requerimiento-autorizacion-entidades-participes-sistema-auxiliar-pagos | Central Bank authorisation needed to take part (Res. BCE-GG-024-2024). Underlying Junta resolutions not opened | Read (official procedure page) |
| Honduras | BCH Acuerdo 13/2022, electronic payment providers | https://www.tsc.gob.hn/web/leyes/Acuerdo-13-2022-BCH.pdf | Authorisation or entry in the BCH special register, for national and foreign entities. Acuerdo 01/2024 is reported as later; check it | Read |
| Dominican Republic | Central Bank, electronic payment entities | https://cdn.bancentral.gov.do/documents/sistema-de-pagos/informacion-general/documents/Requisitos_autorizacion_entidad_de_pago_electronico.pdf | Monetary Board authorisation; minimum paid-in capital RD$19,720,000, adjusted each year | Read |
| Nicaragua | BCN, payment and virtual-asset providers | https://www.bcn.gob.ni/sites/default/files/normas_disposiciones/CD_Norma_Proveedores_PSP_PSAV.pdf | Licence or registration | Extract |
| El Salvador | BCR | https://www.bcr.gob.sv/ | E-money providers | Portal |
| Guatemala | SIB | https://www.sib.gob.gt/ | New AML law reported in force 17 Sep 2026; no e-money statute found | Manual |
| Panama | Superintendencia de Bancos | https://www.superbancos.gob.pa/ | No general payment-systems statute found; confirm with counsel | Portal |
| Bolivia | BCB | https://www.bcb.gob.bo/ | Payment-system rules not reviewed | Portal |
| Paraguay | BCP | https://www.bcp.gov.py/ | Payment-system rules not reviewed | Manual |

## Europe (priority 3)

### European Union / EEA

| Instrument | Source | What to check | Check |
|---|---|---|---|
| PSD2, Directive (EU) 2015/2366 | https://eur-lex.europa.eu/eli/dir/2015/2366/oj | Current licensing and conduct baseline; exclusions such as commercial agent and limited network | Portal |
| SCA RTS, Delegated Regulation (EU) 2018/389 | https://eur-lex.europa.eu/eli/reg_del/2018/389/oj | Exemptions: trusted beneficiaries (Art. 13), recurring same amount and payee (14), low value (16: EUR 30 each, and EUR 100 cumulative or five consecutive), corporate (17), TRA (18) | Read. Check for later amendments |
| PSR, 2023/0210(COD), and PSD3 | https://oeil.europarl.europa.eu/oeil/en/procedure-file?reference=2023/0210(COD) | PSR: Parliament second-reading decision 15 Dec 2026; final act signed 16 Dec 2026; **awaiting Official Journal publication** on the check date. [Council note 17326/26](https://data.consilium.europa.eu/doc/document/ST-17326-2026-INIT/en/pdf) records the Parliament approving the Council position unchanged. PSD2 and the RTS still apply. Do not present PSR duties as in force | Read |
| Instant Payments Regulation (EU) 2024/886 | https://eur-lex.europa.eu/eli/reg/2024/886/oj | Instant euro transfers, equal charges, verification of payee. Customers screened against EU targeted financial sanctions at least every calendar day, in place of screening those lists per transaction | Read |
| DORA, Regulation (EU) 2022/2554 | https://eur-lex.europa.eu/eli/reg/2022/2554/oj | Covers payment and e-money institutions, including exempted ones. Applies from 17 Jan 2025 | Read |
| MiCA, Regulation (EU) 2023/1114 | https://eur-lex.europa.eu/eli/reg/2023/1114/oj | Stablecoin titles from 30 Jun 2024; the rest from 30 Dec 2024; provider transition ended by 1 Jul 2026 at the latest | Read |
| Transfer of Funds Regulation (EU) 2023/1113 | https://eur-lex.europa.eu/eli/reg/2023/1113/oj | Information accompanying fund and crypto-asset transfers | Portal |
| AML Regulation (EU) 2024/1624 | https://eur-lex.europa.eu/eli/reg/2024/1624/oj | General application from 10 Jul 2027 | Read |
| Interchange Fee Regulation (EU) 2015/751 | https://eur-lex.europa.eu/eli/reg/2015/751/oj | Consumer interchange caps, co-badging choice | Portal |
| EBA Single Rulebook Q&A | https://www.eba.europa.eu/single-rule-book-qa | Interpretation of SCA edge cases | Portal |
| EU sanctions map | https://www.sanctionsmap.eu/ | EU regimes differ from OFAC; screen both where both apply | Portal |

### United Kingdom, Türkiye

| Country | Regulator / instrument | Source | What to check | Check |
|---|---|---|---|---|
| UK | Payment Services Regulations 2017 | https://www.legislation.gov.uk/uksi/2017/752/contents | UK rules are separate from EU rules after Brexit. Never assume EEA passporting or that PSR/PSD3 applies | Manual |
| UK | FCA PS25/12 safeguarding, CASS 15 | https://www.fca.org.uk/publications/policy-statements/ps25-12-changes-safeguarding-regime-payments-and-e-money-firms | Supplementary safeguarding regime in force 7 May 2026 | Read |
| UK | PSR (the regulator) APP scams | https://www.psr.org.uk/our-work/app-scams/ | Reimbursement duties on in-scope push payments. "PSR" here is the UK regulator, not the EU regulation | Portal |
| UK | UK Sanctions List | https://www.gov.uk/government/publications/the-uk-sanctions-list | Separate from OFAC and EU lists | Portal |
| Türkiye | Central Bank (TCMB) | https://www.tcmb.gov.tr/wps/wcm/connect/EN/TCMB+EN | Licensing, data localisation | Portal |

## Asia (priority 4)

| Country | Regulator / instrument | Source | What to check | Check |
|---|---|---|---|---|
| India | RBI Payment Aggregator Directions, 2025 | https://rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=12896 | Authorisation, escrow, merchant due diligence, cross-border aggregators | Extract |
| India | RBI Authentication Directions, 2025 | https://rbi.org.in/Scripts/BS_ViewMasDirections.aspx?id=12898 | Two distinct factors for domestic digital payments from 1 Apr 2026 unless exempt. Issuers to validate non-recurring cross-border card-not-present payments on request from 1 Oct 2026 | Extract |
| India | NPCI | https://www.npci.org.in/ | UPI and mandate rules | Manual |
| Singapore | MAS Payment Services Act 2019 | https://www.mas.gov.sg/regulation/acts/payment-services-act | Standard vs. major payment institution. AML notices: PSN01 for specified payment services, PSN02 for digital payment tokens | Extract |
| China | State Council Decree 768, non-bank payment institutions | https://www.gov.cn/zhengce/zhengceku/202312/content_6920725.htm | In force 1 May 2024. Foreign providers serving users in China must set up a licensed payment institution there. Merchant due diligence, agreements and risk monitoring cannot be outsourced (Art. 22). Critical-infrastructure and large-volume personal data stays in China; export needs separate consent (Art. 33) | Read |
| Hong Kong | HKMA | https://www.hkma.gov.hk/eng/key-functions/international-financial-centre/stored-value-facilities-and-retail-payment-systems/ | Stored value facility licence | Portal |
| Japan | FSA, Payment Services Act amendment (Act 66 of 2025) | https://www.nishimura.com/sites/default/files/newsletters/file/finance_law_260812_en.pdf | In force 1 Jun 2026. Collecting from buyers in Japan for an overseas merchant counts as funds transfer unless exempt; exemptions include escrow, platform operators and group companies. Law-firm summary; statute not opened | Extract |
| Japan | Credit Card Security Guidelines | https://docs.adyen.com/industries/markets/japan/credit-card-security-guidelines-compliance-guide | EMV 3-D Secure for online card payments from 1 Apr 2025. Processor documentation; official guideline not opened | Extract |
| South Korea | FSC, Electronic Financial Transactions Act amendment | https://www.fsc.go.kr/po010105/85751?curPage=12 | Payment gateways must place merchant settlement funds under external management, starting at 60% and rising 20 points a year. The FSC release of 27 Nov 2025 expected force about Dec 2026; a law-firm article gives 17 Dec 2026 | Read for the duty and steps; the exact date is Extract |
| Indonesia | Bank Indonesia | https://www.bi.go.id/en/fungsi-utama/sistem-pembayaran/default.aspx | PSP licence (PBI 23/6/2021), QRIS approval | Extract |
| Malaysia | Bank Negara Malaysia, merchant acquiring FAQ | https://www.bnm.gov.my/documents/20124/57659/FAQ+for+Application+to+Provide+Merchant+Acquiring+Services.pdf | Registration applies to firms that contract with merchants and control settlement, enable acceptance, and are **direct** participants of a payment network. Unregistered service is an offence under FSA s. 17 | Read |
| Malaysia | Technology requirements for payment regulatees | https://www.bnm.gov.my/-/pd-techreq-psr | Reported effective 12 Mar 2027, including registered acquirers | Extract |
| Philippines | BSP Circular 1198 (2024) | https://grantthornton.com.ph/globalassets/_markets_/phl/media/revamp/technical-alerts/pdf-files/bsp-circular-no.-1198.pdf | Merchant acquirers need a Merchant Acquisition License and must settle with merchants within two business days of receiving the funds. Circular 1238 (2026) reportedly amends due diligence | Read, via a reproduced copy |
| Thailand | Bank of Thailand | https://www.bot.or.th/en/our-roles/payment-systems.html | Payment Systems Act licences, PromptPay | Portal |
| Vietnam | State Bank of Vietnam | https://sbv.gov.vn/ | Intermediary payment licence | Portal |

## United States and Canada (priority 5)

| Country | Regulator / instrument | Source | What to check | Check |
|---|---|---|---|---|
| US | FinCEN MSB definition, 31 CFR 1010.100(ff)(5) | https://www.law.cornell.edu/cfr/text/31/1010.100 | "Money transmitter" turns on facts and circumstances. The payment-processor exclusion needs all of: facilitating purchase or bill payment for goods or services, through a clearance and settlement system, by agreement with the creditor or seller | Read (2024 CFR edition) |
| US | State money transmission law (MTMA) | https://www.csbs.org/csbs-money-transmission-modernization-act-mtma | Separate from FinCEN; state by state. Adoption is not uniform, and CSBS figures vary by page (31 on this one) | Read |
| US | FinCEN MSB registration, 31 CFR 1022.380 | https://www.law.cornell.edu/cfr/text/31/1022.380 | Register within 180 days of starting, renew for each two-year period, keep an agent list. A business that is an MSB solely as another's agent does not register | Read |
| US | Regulation E preauthorised transfers, 12 CFR 1005.10 | https://www.law.cornell.edu/cfr/text/12/1005.10 | Recurring debits need written or similarly authenticated consent, with a copy to the consumer. Stop-payment right up to three business days before. Notice when the amount varies | Read |
| US | Regulation E, error resolution and remittances | https://www.law.cornell.edu/cfr/text/12/part-1005 | Error resolution (1005.11), remittance disclosures (1005.30 onward) | Portal |
| US | Regulation II debit routing, 12 CFR 235.7 | https://www.law.cornell.edu/cfr/text/12/235.7 | Every electronic debit transaction must be able to run on at least two unaffiliated networks | Read |
| US | State surcharge law: Connecticut | https://portal.ct.gov/dcp/legal/credit-card-surcharge | Surcharges prohibited; genuine cash discounts allowed | Read |
| US | State surcharge law: New York, Massachusetts | https://www.nysenate.gov/legislation/laws/GBS/518 | New York: post the total card price and charge no more than the card cost. Massachusetts: reported as prohibited. Statutes not opened | Extract |
| US | Illinois Interchange Fee Prohibition Act | https://www.americanbanker.com/news/illinois-delays-embattled-swipe-fee-ban-again | Reported as delayed to 1 Jul 2027 and partly enjoined; an OCC interim rule asserts preemption | Extract |
| US | Nacha fraud monitoring, phase 2 | https://www.nacha.org/rules/risk-management-topics-fraud-monitoring-phase-2 | From 19 Jun 2026 (practically 22 Jun) **all** non-consumer originators, third-party senders and providers need risk-based fraud monitoring, reviewed at least annually. Pre-processing monitoring is not required | Read |
| US | GENIUS Act, OCC final rule | https://www.occ.gov/news-issuances/bulletins/2026/bulletin-2026-50.html | Payment stablecoin issuers; Act and OCC rule effective 18 Jan 2027. Other agencies' rules not checked | Read |
| Canada | Retail Payment Activities Act, Bank of Canada | https://www.bankofcanada.ca/core-functions/retail-payments-supervision/ | PSP registration since Nov 2024; risk-management and safeguarding duties since 8 Sep 2025 | Read |
| Canada | FINTRAC MSB | https://fintrac-canafe.canada.ca/msb-esm/msb-eng | Separate registration from the RPAA | Portal |

## Middle East

| Country | Regulator / instrument | Source | What to check | Check |
|---|---|---|---|---|
| Saudi Arabia | SAMA Implementing Regulations, Payments Law | https://rulebook.sama.gov.sa/en/implementing-regulations-payments-and-payment-services-law | Dated 13 Jun 2023, in force. Replaces the 2020 PSP rules, whose PDFs are still online | Read |
| UAE | CBUAE Retail Payment Services and Card Schemes Regulation | https://www.centralbank.ae/media/2s0n1l0y/cbuae-issues-retail-payment-services-and-card-schemes-regulation-en.pdf | Service-category licences; card schemes licensed too. DIFC and ADGM have their own regulators | Extract |
| Bahrain | CBB | https://www.cbb.gov.bh/ | Payment service provider licensing | Portal |
| Israel | Bank of Israel | https://www.boi.org.il/en/ | Payment services rules | Portal |

## Africa

| Country | Regulator / instrument | Source | What to check | Check |
|---|---|---|---|---|
| Nigeria | CBN | https://www.cbn.gov.ng/PaymentsSystem/ | Licence categories for switching, PSSP and mobile money | Portal |
| South Africa | SARB | https://www.resbank.co.za/en/home/what-we-do/payments-and-settlements | National Payment System Act; reform in progress | Portal |
| Kenya | CBK | https://www.centralbank.go.ke/national-payments-system/ | National Payment System Act; reform proposals in 2026 | Manual |
| Ghana | Bank of Ghana | https://www.bog.gov.gh/payment-systems/ | Payment Systems and Services Act licences | Portal |
| Egypt | CBE | https://www.cbe.org.eg/en/payment-systems-and-services | Payment facilitator and aggregator rules | Manual |
| West African monetary union | BCEAO | https://www.bceao.int/fr | One central bank for eight countries | Portal |
| Cross-border | PAPSS | https://papss.com/ | Pan-African settlement; a rail, not a licence | Portal |

## Oceania

| Country | Regulator / instrument | Source | What to check | Check |
|---|---|---|---|---|
| Australia | RBA merchant card costs and surcharging review | https://www.rba.gov.au/payments-and-infrastructure/review-of-retail-payments-regulation/2026-03/ | Surcharging removed on eftpos, Mastercard and Visa from 1 Oct 2026. American Express, UnionPay and PayPal chose to follow; the RBA does not regulate those | Read |
| Australia | AUSTRAC | https://www.austrac.gov.au/ | AML/CTF registration and programme duties | Manual |
| New Zealand | Commerce Commission | https://www.comcom.govt.nz/regulated-industries/ | Retail payment system regulation | Portal |

## Change calendar

| Date | Change | Check |
|---|---|---|
| 1 Jan 2027 | Costa Rica: 2027 card fee caps apply, unchanged from before | Read |
| 9 Jan 2027 | EU: PSPs in non-euro member states must be able to receive instant euro transfers | Read |
| 18 Jan 2027 | US: GENIUS Act and OCC stablecoin rule effective | Read |
| 31 Jan, 31 Mar, 31 May 2027 | Chile: three filing deadlines for transitional card operators | Read |
| 12 Mar 2027 | Malaysia: technology requirements for payment regulatees | Extract |
| 30 Mar 2027 | Mexico: card-network participants operating without a CNBV key file their documents | Read |
| 9 Apr 2027 | EU: payment and e-money institutions must receive instant euro transfers; those in the euro area must also send | Read |
| 1 Jul 2027 | Mexico: transitional interchange caps apply | Read |
| 1 Jul 2027 | US: Illinois Interchange Fee Prohibition Act, reported date | Extract |
| Jul 2027 | Costa Rica: issuers show which cards are enabled in digital wallets (RSTP Art. 13) | Read |
| 9 Jul 2027 | EU: non-euro member states, sending and verification of payee | Read |
| 10 Jul 2027 | EU: AML Regulation applies generally | Read |
| 1 Sep 2027 | Argentina: operational and fraud risk duties fully in force for payment-account providers | Read |
| Dec 2027 | Costa Rica: acquirers meet the online-payment requirements (RSTP Art. 33) | Read |
| 31 Dec 2027 | Mexico: acquirers and aggregators file their merchant register | Read |
| After OJ publication | EU: PSR and PSD3. Secondary sources report general application 21 months after entry into force | Extract |
| Feb, Jun, Oct | FATF list updates | Read |

## Engineering references (not law)

| Source | Use for |
|---|---|
| https://cheatsheetseries.owasp.org/cheatsheets/Third_Party_Payment_Gateway_Integration_Cheat_Sheet.html | Gateway integration review |
| https://github.com/OWASP/ASVS · https://mas.owasp.org/MASVS/ | Web and mobile security requirements |
| https://csrc.nist.gov/pubs/sp/800/57/pt1/r5/final | Key management |
| https://docs.stripe.com/llms.txt · https://docs.adyen.com/llms.txt | Machine-readable `[L4]` documentation indexes; find the current page before citing |
| https://docs.dlocal.com/ · https://www.mercadopago.com.br/developers/en/docs · https://razorpay.com/docs/ · https://developer.flutterwave.com/docs · https://docs.checkout.com/ · https://docs.worldpay.com/ | `[L4]` docs for regional and global processors the core catalog omits |
| https://github.com/moov-io/watchman · https://github.com/moov-io/ach | Open-source sanctions screening and ACH file handling to study |

## Updating this file

Open the source, read the clause, then change the mark and the check date. Never raise a row to `Read` from a search result or from memory.

## Next action

Next action: `@trx-compliance-geo region - <country>` for each country the system operates in.
