# ⚡ BẢNG TRA CỨU LISP AUTOCAD & PHÍM TẮT

> 125 tiện ích · tự sinh lúc 16/12/2026 — đừng sửa tay, sửa `TRA_CUU_LISP_AUTOCAD.csv` rồi chạy `python tools/build_catalog.py`.
> Bảng tra cứu trực quan (tìm kiếm, copy lệnh, tải từng file): [`TRA_CUU_LISP_AUTOCAD.html`](TRA_CUU_LISP_AUTOCAD.html) · [CSV cho Excel](TRA_CUU_LISP_AUTOCAD.csv)

**Cách cài:** `APPLOAD` (hoặc kéo thả file vào AutoCAD) → chọn file `.lsp` / `.vlx` / `.fas`. Muốn tự nạp mỗi lần mở CAD: `APPLOAD` → *Startup Suite*.

## Mục lục

- [Block (12)](#block)
- [Dimension & Leader (11)](#dimension--leader)
- [Text & Font (21)](#text--font)
- [Hatch (Mặt cắt) (8)](#hatch-mặt-cắt)
- [Polyline & Hình học (16)](#polyline--hình-học)
- [Layer & Hiển thị (7)](#layer--hiển-thị)
- [In ấn tự động (3)](#in-ấn-tự-động)
- [Trắc địa & Tọa độ (3)](#trắc-địa--tọa-độ)
- [Kiến trúc - Kết cấu (3)](#kiến-trúc---kết-cấu)
- [Đánh số tự động (1)](#đánh-số-tự-động)
- [Dọn dẹp & Tối ưu (3)](#dọn-dẹp--tối-ưu)
- [Hình học 2D/3D (1)](#hình-học-2d3d)
- [Tiện ích vẽ nhanh (3)](#tiện-ích-vẽ-nhanh)
- [Tiện ích khác (33)](#tiện-ích-khác)

## Block

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `ATB` | [ATB_AddObjectsToBlockV1-2.lsp](ATB_AddObjectsToBlockV1-2.lsp) | Thêm nhanh các đối tượng bên ngoài vào bên trong định nghĩa Block có sẵn. |
| `test` | [CBA_CountBlocksByAttribValue.lsp](CBA_CountBlocksByAttribValue.lsp) | Tiện ích quản lý và xử lý Block. |
| `CBO` | [CBO_Change_Block_Origin.lsp](Favorite/CBO_Change_Block_Origin.lsp) | Thay đổi điểm gốc (Origin) của Block nhưng GIỮ NGUYÊN 100% VỊ TRÍ các đối tượng trên bản vẽ (hỗ trợ Dynamic Block, tự động ATTSYNC, mở khóa layer). |
| `cb / rb` | [CRB_CopyRenameBlockV1-5.lsp](CRB_CopyRenameBlockV1-5.lsp) | Copy block đồng thời tự động đổi tên thành block mới độc lập. |
| `dbcount` | [DBC_DBCountV1-1.lsp](DBC_DBCountV1-1.lsp) | Đếm số lượng Dynamic Block theo từng trạng thái tham số (Visibility). |
| `delblocks` | [DBLK_DeleteBlocksV1-1.lsp](DBLK_DeleteBlocksV1-1.lsp) | Xóa nhanh hàng loạt Block theo tên chỉ định khỏi toàn bộ bản vẽ. |
| `DSIB_V2` | [DSIB_Delete_Solid_In_Block.lsp](Favorite/DSIB_Delete_Solid_In_Block.lsp) | Quét và xóa sạch các đối tượng Solid / Wipeout ẩn bên trong Block. |
| `EXPM` | [EXPM_ExplodeM.vlx](EXPM_ExplodeM.vlx) | Phá khối (Explode) các Block cứng đầu: Anonymous block (*U, *E), minser block bị khóa. |
| `MB` | [MB_MatchBlock.lsp](MB_MatchBlock.lsp) | Sao chép thuộc tính và biến đổi các block đích thành block nguồn (Match Block). |
| `MU` | [MU_MakeUniqueBlock.lsp](MU_MakeUniqueBlock.lsp) | Tách block được chọn thành định nghĩa block riêng biệt (Make Unique) không làm ảnh hưởng block cũ. |
| `QB` | [QB_QuickBlock.lsp](QB_QuickBlock.lsp) | Đóng Block nhanh từ các đối tượng chỉ bằng 1 cú click. |
| `SELBLK / SELBLKS / SELBLKN` | [SB_SelBlk.lsp](SB_SelBlk.lsp) | Chọn nhanh tất cả các Block có cùng tên trên toàn bộ bản vẽ. |

## Dimension & Leader

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `AML` | [AML_AlignMLeader.lsp](AML_AlignMLeader.lsp) | Công cụ xử lý kích thước và ghi chú Leader. |
| `CD` | [CD_CUTDIM.lsp](Favorite/CD_CUTDIM.lsp) | Cắt ngắn chân Dim và căn thẳng hàng các đường gióng kích thước đều nhau. |
| `CD` | [CD_CUTDIM_Q.lsp](CD_CUTDIM_Q.lsp) | Cắt ngắn chân Dim và căn thẳng hàng các đường gióng kích thước đều nhau. |
| `CDL` | [CDL_Change_Dim_Layer.lsp](CDL_Change_Dim_Layer.lsp) | Chuyển toàn bộ các đối tượng kích thước về đúng Layer Dim quy chuẩn. |
| `DM` | [DM_Align_Mleader.lsp](DM_Align_Mleader.lsp) | Gióng hàng các đường Multileader (MLeader) thẳng hàng theo 2 điểm. |
| `FTD` | [FTD_Scale_Ko_Nhay_Dim.lsp](FTD_Scale_Ko_Nhay_Dim.lsp) | Scale hình vẽ mà giữ nguyên giá trị kích thước Dimension (không bị nhảy số). |
| `LEADERTOMLEADER / TEXTTOMLEADER / TML / TTML` | [L2M_LeaderToMLeader.lsp](L2M_LeaderToMLeader.lsp) | Chuyển đổi Leader thường thành Multileader (MLeader). |
| `PL2ML` | [PL2ML_PolylineToMLeader.vlx](PL2ML_PolylineToMLeader.vlx) | Công cụ xử lý kích thước và ghi chú Leader. |
| `RTD` | [RTD_FilterOutDimTextLeader.lsp](RTD_FilterOutDimTextLeader.lsp) | Công cụ xử lý kích thước và ghi chú Leader. |
| `SCC` | [SCC_Scale_Giu_Nguyen_Dim.lsp](SCC_Scale_Giu_Nguyen_Dim.lsp) | Scale hình vẽ mà giữ nguyên giá trị kích thước Dimension (không bị nhảy số). |
| `SLD` | [SLD_SetLayerDim.lsp](SLD_SetLayerDim.lsp) | Chuyển toàn bộ các đối tượng kích thước về đúng Layer Dim quy chuẩn. |

## Text & Font

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `ATT2TXT` | [A2T_Att2Txt.lsp](A2T_Att2Txt.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| `AT` | [AT_AlignTextV1-4.lsp](AT_AlignTextV1-4.lsp) | Căn lề, gióng hàng Text/MText động theo đường cong/thẳng. |
| `ATC` | [ATC_AlignTextToCurveV1-4.lsp](ATC_AlignTextToCurveV1-4.lsp) | Căn lề, gióng hàng Text/MText động theo đường cong/thẳng. |
| `CAV` | [CAV_CountAttributeValuesV1-1.lsp](CAV_CountAttributeValuesV1-1.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| `CMA` | [CMA_ConvertMAttribute.lsp](CMA_ConvertMAttribute.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| `COT` | [COT_Convert_Old_Table.lsp](COT_Convert_Old_Table.lsp) | Chuyển đổi bảng kẻ từ Line/Text cũ sang đối tượng AutoCAD Table chuẩn. |
| `CTS` | [CTS_ChangeTextStyleProps.lsp](CTS_ChangeTextStyleProps.lsp) | Đổi hàng loạt thuộc tính của Text Style (Font, hệ số co dãn, chiều cao). |
| `CTX` | [CTX_CopySwapTextV1-8.lsp](CTX_CopySwapTextV1-8.lsp) | Sao chép đè hoặc hoán đổi (Swap) nội dung giữa 2 Text bất kỳ. |
| `CVF` | [CVF_ConvertFont.vlx](CVF_ConvertFont.vlx) | Chuyển đổi bảng mã phông chữ tiếng Việt (TCVN3, VNI sang Unicode). |
| `TxAlign` | [DTA_DynamicTextAlignV1-6.lsp](DTA_DynamicTextAlignV1-6.lsp) | Căn lề, gióng hàng Text/MText động theo đường cong/thẳng. |
| `FIXFONT` | [FF_FixFont.lsp](FF_FixFont.lsp) | Sửa lỗi font chữ tiếng Việt, tự động khôi phục font style chuẩn. |
| `MET` | [MET_EditText.lsp](MET_EditText.lsp) | Sửa nội dung chuỗi Text liên tục bằng cách click chuột. |
| `MTP` | [MTP_MatchTextProps.lsp](MTP_MatchTextProps.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| `MTS` | [MTS_MergeTextStyle.lsp](MTS_MergeTextStyle.lsp) | Gộp các kiểu Text Style trùng lặp về một kiểu chuẩn duy nhất. |
| `SLT` | [SLT_SetLayerText.lsp](SLT_SetLayerText.lsp) | Chuyển toàn bộ Text sang đúng Layer quy định cho chữ. |
| `SRX` | [SRX_SRXTEXT.vlx](SRX_SRXTEXT.vlx) | Tìm kiếm và thay thế Text/MText/Attribute hàng loạt cực mạnh bằng Regex. |
| `SSETVAL` | [SSETVAL__v100__Select_Block_from_Attribute_Value.lsp](SSETVAL__v100__Select_Block_from_Attribute_Value.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| `T2E` | [T2E_Text2Elev.vlx](T2E_Text2Elev.vlx) | Gán cao độ Z cho điểm/đối tượng từ nội dung Text số. |
| `txt2pt` | [T2P_Txt2Pt.lsp](T2P_Txt2Pt.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| `T2T` | [T2T_Txt2Tag.lsp](T2T_Txt2Tag.lsp) | Công cụ định dạng, căn gióng và biên tập chữ Text. |
| `VNI2UNI / V2U` | [V2U_VniToArial.lsp](Favorite/V2U_VniToArial.lsp) | Chuyển Text Style dùng font VNI về Arial và đổi nội dung chữ VNI sang Unicode (Telex) cho TEXT, MTEXT, ATTRIB/ATTDEF, DIMENSION, MLEADER, TABLE. |

## Hatch (Mặt cắt)

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `DrawHatch / SaveHatch` | [DH_DrawHatch.lsp](DH_DrawHatch.lsp) | Vẽ và tạo nhanh vùng Hatch theo pick điểm. |
| `HA2LSEL / H2LSEL` | [H2L_H2LSel.lsp](H2L_H2LSel.lsp) | Chuyển đường bao Hatch thành đường Polyline/Line. |
| `Hatch2Solid` | [H2S_Hatch2Solid.lsp](H2S_Hatch2Solid.lsp) | Chuyển nhanh toàn bộ mẫu Hatch đã chọn thành mẫu đặc màu (Solid). |
| `HB` | [HB_HatchB.lsp](HB_HatchB.lsp) | Tái tạo lại đường biên bao (Boundary) cho Hatch bị mất viền. |
| `HMA` | [HMA_MatchHatch_hma_hmna.lsp](HMA_MatchHatch_hma_hmna.lsp) | Match thuộc tính Hatch (hoặc match giữ nguyên góc xoay/tỷ lệ). |
| `MH` | [MH_MergeHatch.lsp](MH_MergeHatch.lsp) | Gộp nhiều vùng Hatch riêng lẻ thành 1 đối tượng Hatch duy nhất. |
| `SLH` | [SLH_SetLayerHatch.lsp](SLH_SetLayerHatch.lsp) | Chuyển toàn bộ Hatch sang đúng Layer quy định cho Hatch. |
| `HBD` | [HBD_HatchBoundary.lsp](HBD_HatchBoundary.lsp) | Tạo hàng loạt đường bao (Boundary dạng Polyline) cho các đối tượng Hatch được chọn. |

## Polyline & Hình học

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `polyout / mpolyout` | [APO_AdvancedPolyOutlineV1-1.lsp](Favorite/APO_AdvancedPolyOutlineV1-1.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |
| `C2P` | [C2P_CircleToPolyline.lsp](C2P_CircleToPolyline.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| `Change_MLine` | [CML_Change_MLine.lsp](CML_Change_MLine.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| `CNL` | [CNL_ConnectLines.lsp](CNL_ConnectLines.lsp) | Nối các đầu mút đường thẳng chạm vào nhau. |
| `LWBL` | [LWBL_Lineweight_By_Layer.lsp](LWBL_Lineweight_By_Layer.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| `ML2PL` | [ML2PL_MLines2PLinesV1-1.lsp](ML2PL_MLines2PLinesV1-1.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| `MPL` | [MPL_MPlineV1-1.lsp](MPL_MPlineV1-1.lsp) | Vẽ đường Polyline nhiều đoạn song song. |
| `OB2WO` | [OB2WO_Object2Wipeout.lsp](Favorite/OB2WO_Object2Wipeout.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| `OPL` | [OLP_OutlineLWPolyline.lsp](OLP_OutlineLWPolyline.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |
| `outline` | [OO_OutlineObjectsV1-1.lsp](Favorite/OO_OutlineObjectsV1-1.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |
| `P2L` | [P2L_Polyline_To_Leader.lsp](P2L_Polyline_To_Leader.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| `nn / dem` | [PE_PeditTools.lsp](PE_PeditTools.lsp) | Biên tập Polyline nâng cao (Pedit mở rộng & đếm đối tượng). |
| `pc / pj / pw` | [PT_PolyToolsV1-0.lsp](PT_PolyToolsV1-0.lsp) | Bộ công cụ nâng cao cho Polyline (đảo chiều, nắn góc, lọc đỉnh). |
| `R2P` | [R2P_Region2Poly.vlx](R2P_Region2Poly.vlx) | Chuyển đổi miền kín (Region) thành đường Polyline (LWPolyline). |
| `SL` | [SL_Slope_EN4all.lsp](SL_Slope_EN4all.lsp) | Công cụ xử lý đường nét và hình học Polyline. |
| `VPO` | [VPO_VPOutlineV1-3.lsp](VPO_VPOutlineV1-3.lsp) | Tạo đường bao viền biên dạng ngoài bao bọc cụm đối tượng hoặc tạo nét đôi. |

## Layer & Hiển thị

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `recount` | [BLOCK_COUNT.lsp](BLOCK_COUNT.lsp) | Quản lý và điều khiển hiển thị Layer. |
| `AllToByLayer` | [BYL_AllToByLayer.lsp](BYL_AllToByLayer.lsp) | Đưa toàn bộ độ dày nét / màu sắc về ByLayer chuẩn. |
| `CCL` | [CCL_Change_Color.lsp](CCL_Change_Color.lsp) | Quản lý và điều khiển hiển thị Layer. |
| `DelHiddenLayers` | [DHL_DelHiddenLayer.lsp](DHL_DelHiddenLayer.lsp) | Xóa sạch toàn bộ các Layer đang bị tắt (Off / Freeze) và đối tượng trong đó. |
| `LCB` | [LCB_LayerByColor.lsp](LCB_LayerByColor.lsp) | Tự động phân chia và chuyển layer theo màu sắc đối tượng. |
| `LV / UV` | [LV-UV_LockUnlockViewport.lsp](LV-UV_LockUnlockViewport.lsp) | Khóa nhanh (LV) hoặc mở khóa (UV) khung nhìn Viewport trong layout. |
| `VIS` | [VIS_HideShow.lsp](VIS_HideShow.lsp) | Ẩn (Hide) các đối tượng được chọn và Hiện lại (Show) khi cần. |

## In ấn tự động

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `PLOTKB` | [PKB_Plot_Khung_Ten_A1.lsp](PKB_Plot_Khung_Ten_A1.lsp) | Tự động nhận diện khung tên và in ấn hàng loạt bản vẽ (Model & Layout) cực nhanh. |
| `plotview` | [PV_PlotView_GR.lsp](PV_PlotView_GR.lsp) | Tự động nhận diện khung tên và in ấn hàng loạt bản vẽ (Model & Layout) cực nhanh. |
| `TPL` | [TPL_Print_Multiple_Sheets.vlx](TPL_Print_Multiple_Sheets.vlx) | Tự động nhận diện khung tên và in ấn hàng loạt bản vẽ (Model & Layout) cực nhanh. |

## Trắc địa & Tọa độ

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `TD` | [TD_Lay_Toa_Do_VN2000.vlx](TD_Lay_Toa_Do_VN2000.vlx) | Trích xuất tọa độ VN-2000 và tự động xuất bảng kê tọa độ ranh đất, cọc móng. |
| `TD2PL` | [TD2PL_TD2PL.lsp](TD2PL_TD2PL.lsp) | Trích xuất tọa độ VN-2000 và tự động xuất bảng kê tọa độ ranh đất, cọc móng. |
| `ZZTEST` | [ZZ_TestDummy.lsp](ZZ_TestDummy.lsp) | Lisp thu de kiem tra tu cap nhat bang tra cuu. |

## Kiến trúc - Kết cấu

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `CX` | [CX_CuaXoa.lsp](CX_CuaXoa.lsp) | Cắt xóa tim tường mở cửa, vẽ nét cắt zíc zắc hoặc tạo khoảng hở giao nhau. |
| `GAP` | [GAP_CatNetGiao.lsp](GAP_CatNetGiao.lsp) | Cắt xóa tim tường mở cửa, vẽ nét cắt zíc zắc hoặc tạo khoảng hở giao nhau. |
| `NC` | [NC_NetCat.lsp](NC_NetCat.lsp) | Cắt xóa tim tường mở cửa, vẽ nét cắt zíc zắc hoặc tạo khoảng hở giao nhau. |

## Đánh số tự động

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `NumInc` | [NINC_NumIncV3-3.lsp](NINC_NumIncV3-3.lsp) | Đánh số thứ tự tự động tăng dần (Number Increment) cho Text/Block. |

## Dọn dẹp & Tối ưu

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `APU` | [APU_AutoPurge_AllDrawings.lsp](APU_AutoPurge_AllDrawings.lsp) | Dọn dẹp rác dictionary, purge bản vẽ và diệt virus acad.lsp độc hại. |
| `AV` | [AV_AutoCAD_AntiVirus_Protection.fas](AV_AutoCAD_AntiVirus_Protection.fas) | Dọn dẹp rác dictionary, purge bản vẽ và diệt virus acad.lsp độc hại. |
| `PDI` | [PDI_PurgeDictionaryItems.fas](PDI_PurgeDictionaryItems.fas) | Dọn dẹp rác dictionary, purge bản vẽ và diệt virus acad.lsp độc hại. |

## Hình học 2D/3D

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `FLAT` | [FLAT_Dua_Cao_Do_Z_Ve_0.lsp](FLAT_Dua_Cao_Do_Z_Ve_0.lsp) | Đưa toàn bộ cao độ Z của mọi đối tượng về mặt phẳng Z=0 phẳng tuyệt đối. |

## Tiện ích vẽ nhanh

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `BFIND` | [BFIND_BFindV2-0.lsp](BFIND_BFindV2-0.lsp) | Các tiện ích vẽ nhanh: Bounding box scale, Create Similar, Wipeout, Tìm kiếm. |
| `CS` | [CS_CreateSimilar.lsp](Favorite/CS_CreateSimilar.lsp) | Các tiện ích vẽ nhanh: Bounding box scale, Create Similar, Wipeout, Tìm kiếm. |
| `SBB` | [SBB_ScaleBB.vlx](SBB_ScaleBB.vlx) | Các tiện ích vẽ nhanh: Bounding box scale, Create Similar, Wipeout, Tìm kiếm. |

## Tiện ích khác

| Lệnh | Tệp | Mô tả |
|---|---|---|
| `AF` | [AF_LengthAreaFieldV1-3.lsp](AF_LengthAreaFieldV1-3.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `layset / LAYLCK / LAYULK / LK` | [BL-TL_LispTatLop.lsp](BL-TL_LispTatLop.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `BoxObj` | [BOX_BoxObj.lsp](BOX_BoxObj.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `c2er` | [C2E_CircleToEllipse.lsp](C2E_CircleToEllipse.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `C2L` | [C2L_Copy2LayoutsV1-1.lsp](C2L_Copy2LayoutsV1-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `chuyendoifont` | [CFU_Chuyen unicode.lsp](CFU_Chuyen%20unicode.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `CKC` | [CKC_ChenKhoangCach.lsp](CKC_ChenKhoangCach.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `COUNT` | [COUNT_CountV1-5.lsp](COUNT_CountV1-5.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `CPS` | [CPS_CopyGiaSo.lsp](CPS_CopyGiaSo.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `CS` | [CS_ChainSelV1-1.lsp](Favorite/CS_ChainSelV1-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `D1` | [D1_Lisp_Cua.lsp](D1_Lisp_Cua.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `DF` | [DF_CopyOffset_DF.lsp](DF_CopyOffset_DF.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `DynOff` | [DO_DynOffV2-1.lsp](DO_DynOffV2-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `fieldobjects` | [FO_FieldObjectsV1-1.lsp](FO_FieldObjectsV1-1.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `FOO` | [FOO_Foo.lsp](FOO_Foo.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `GG` | [GG_gg.lsp](GG_gg.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `HA1 / HA2` | [HA_ha1_ha2.lsp](HA_ha1_ha2.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `IST` | [IST_ist.lsp](IST_ist.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `LCON` | [LCON_LispConlection.vlx](LCON_LispConlection.vlx) | Tiện ích biên tập bản vẽ AutoCAD. |
| `MM` | [MM_MakeMore.lsp](MM_MakeMore.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `jj` | [NPL_NoiPL.lsp](NPL_NoiPL.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `PTM` | [PTM_PtManagerV2-4.lsp](PTM_PtManagerV2-4.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `RLTF` | [RLTF_RLTF.lsp](RLTF_RLTF.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `90 / -90 / 45 / -45` | [RO_XoayGocNhanh_Lisp3.lsp](RO_XoayGocNhanh_Lisp3.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `RSC` | [RSC_Reset_Scale.lsp](RSC_Reset_Scale.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `SPIN` | [SPIN_SPIN.lsp](SPIN_SPIN.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `SSD` | [SSD_SSD.lsp](SSD_SSD.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `STT` | [STT_stt.lsp](STT_stt.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `12 / LAYSET / LAYCUR / 2` | [TH_Lisp_Cad_Tong_Hop.lsp](TH_Lisp_Cad_Tong_Hop.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `TKH` | [TKH_tkh_do_ha.lsp](TKH_tkh_do_ha.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `TKK` | [TKK_tkk.lsp](TKK_tkk.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `TL` | [TL_TinhChieuDai_tl.lsp](TL_TinhChieuDai_tl.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
| `XR` | [XR_XrefRename.lsp](XR_XrefRename.lsp) | Tiện ích biên tập bản vẽ AutoCAD. |
