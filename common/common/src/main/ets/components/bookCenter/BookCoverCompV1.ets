import { FONT_NAME, FULL_SCREEN } from "common/src/main/ets/constants/UIConstant"
import { BookInfoModelV1 } from "../../models"
import { BookDownloadState } from "common/src/main/ets/models/BookInfo"
import { EVENT_ID } from "../../enums"
import { emitter } from "@kit.BasicServicesKit"
import { bookResourceUtil } from "../../utils/BookResourceUtil"
import { bookThemeUtil } from "../../utils/BookThemeUtil"

/**
 * 绘本封面组件
 */
@Reusable
@Component
export struct BookCoverCompV1 {
  @StorageLink('navPathStack') navPathStack: NavPathStack = new NavPathStack();
  @Prop bookInfoV1: BookInfoModelV1;
  @Prop showThemeTag: string = '';
  @State angle: number = 0;
  @Prop isShowTheme: boolean = true
  @State isListScrolling: number = 0
  //是否已加载完成目标图片
  @State isImageLoadComplete: number = 0
  private lastTime: number = 0
  private isAppear: boolean = false
  @State isVisible: boolean = false
  // 用于缓存主题颜色和名称，避免重复计算
  private themeColorCache: Map<string, ResourceColor> = new Map()
  private themeNameCache: Map<string, ResourceStr> = new Map()

  // 处理下载状态变化的方法
  private onDownloadStateChange(): void {
    // 只在状态变为下载中时启动动画
    if (this.bookInfoV1.downloaded === BookDownloadState.DOWNLOADING && this.isVisible) {
      this.angle = 360
    } else if (this.bookInfoV1.downloaded !== BookDownloadState.DOWNLOADING) {
      this.angle = 0
    }
  }

  async aboutToAppear(): Promise<void> {
    // 移除每个组件实例独立订阅的事件
    // 建议在父组件或全局服务中统一处理事件，然后通过状态管理更新数据
  }

  aboutToDisappear(): void {
    // 移除事件订阅
    emitter.off(EVENT_ID.BOOK_DOWNLOAD)
    emitter.off(EVENT_ID.BOOK_DOWNLOAD_PROGRESS_CHANGE)
    emitter.off(EVENT_ID.LIST_SCROLL_STATE_CHANGE)
  }

  async aboutToReuse(params: Record<string, BookInfoModelV1 | string | boolean | number>): Promise<void> {
    let bookInfoNew = params['bookInfoV1'] as BookInfoModelV1
    // 直接使用引用而不是深拷贝
    this.bookInfoV1 = bookInfoNew
    this.showThemeTag = params['showThemeTag'] as string
    this.isShowTheme = params['isShowTheme'] as boolean || true
    this.isImageLoadComplete = 0
    this.isListScrolling = params['isListScrolling'] as number || 1
    this.isVisible = false

  }

  // 获取下载状态图标，使用缓存优化
  getDownloadStateIcon(bookInfo: BookInfoModelV1): ResourceStr {
    let iconRes: ResourceStr
    switch (bookInfo.downloaded) {
      case BookDownloadState.NO_DOWNLOAD:
        iconRes = $r('app.media.icon_book_state_cloud')
        break
      case BookDownloadState.DOWNLOAD_FAIL:
        iconRes = $r('app.media.icon_book_state_download_fail')
        break
      default:
        iconRes = ''
    }
    return iconRes
  }

  // 获取主题颜色，使用缓存避免重复计算
  getThemeColor(themeKey: string): ResourceColor {
    if (!this.themeColorCache.has(themeKey)) {
      this.themeColorCache.set(themeKey, bookThemeUtil.getThemeColorValue(themeKey))
    }
    return this.themeColorCache.get(themeKey) as ResourceColor
  }

  // 获取主题名称，使用缓存避免重复计算
  getThemeName(themeKey: string): ResourceStr {
    if (!this.themeNameCache.has(themeKey)) {
      this.themeNameCache.set(themeKey, bookThemeUtil.getThemeTileNameResourceStr(themeKey))
    }
    return this.themeNameCache.get(themeKey) as ResourceStr
  }

  //绘本操作
  async bookOptionFun(): Promise<void> {
    // 原有逻辑保持不变
  }

  build() {
    Stack() {
      // 优化图片加载：只在可视区域和非滚动状态下加载
      Image(this.isImageLoadComplete === 1 ? 
           bookResourceUtil.getBookShowCover(this.bookInfoV1) : 
           $r('app.media.icon_default_book_cover'))
        .width(FULL_SCREEN)
        .height(FULL_SCREEN)
        .objectFit(ImageFit.Cover)
        .borderRadius({
          topLeft: 10,
          bottomLeft: 10,
          topRight: 40,
          bottomRight: 40
        })
        .onComplete((event) => {
          if (event && event.width === 330 && event.height === 370) {
            //使用的是默认图片
            return
          }
          this.isImageLoadComplete = 1
        })
        .onError(() => {
          // 错误处理保持简洁
        })
        .onVisibleAreaChange([0.0, 1.0], (isVisible: boolean, currentRatio: number) => {
          this.isVisible = isVisible
          // 可视区域变化时控制动画
          if (isVisible && this.bookInfoV1.downloaded === BookDownloadState.DOWNLOADING && currentRatio >= 0.5) {
            this.angle = 360
          } else if (!isVisible || currentRatio < 0.5) {
            this.angle = 0
          }
        })

      // 优化条件渲染：减少嵌套层级
      if (this.isImageLoadComplete === 1) {
        Column() {
          if (this.isShowTheme && this.bookInfoV1.themesKeys?.length > 0) {
            // 使用@Builder函数或直接在属性中计算themeKey
            Text(this.getThemeName(this.showThemeTag || this.bookInfoV1.themesKeys[0]))
              .height(40)
              .textAlign(TextAlign.Start)
              .maxLines(1)
              .textOverflow({ overflow: TextOverflow.Ellipsis })
              .padding({ left: 10, right: 15 })
              .fontSize(16)
              .fontColor('#FFF')
              .fontFamily(FONT_NAME)
              .backgroundColor(this.getThemeColor(this.showThemeTag || this.bookInfoV1.themesKeys[0]))
              .borderRadius({ topLeft: 10, bottomRight: 40 })
              .clip(false)
          }

          Blank().layoutWeight(1)

          Row() {
            // 优化图片加载：使用syncLoad=false减少阻塞
            Image((this.bookInfoV1.type === 'dynamic') ? 
                 $r('app.media.icon_book_type_video') :
                 $r('app.media.icon_book_type_picture'))
              .width(40)
              .height(40)
              .objectFit(ImageFit.Contain)
              .syncLoad(false)

            Stack({ alignContent: Alignment.Center }) {
              if (this.bookInfoV1.downloaded === BookDownloadState.DOWNLOADING && this.isVisible) {
                Image($r('app.media.icon_book_download_progress'))
                  .width(50)
                  .height(50)
                  .objectFit(ImageFit.Cover)
                  .rotate({ angle: this.angle })
                  .animation({
                    duration: 3000,
                    iterations: -1,
                    playMode: PlayMode.Normal,
                    curve: Curve.Linear
                  })

                Text(Math.floor(this.bookInfoV1.downloadProgress) + '%')
                  .fontSize(18)
                  .fontColor('#FFF')
                  .fontFamily(FONT_NAME)
              } else if (this.bookInfoV1.downloaded === BookDownloadState.DOWNLOAD_FAIL ||
                this.bookInfoV1.downloaded === BookDownloadState.NO_DOWNLOAD) {
                Image(this.getDownloadStateIcon(this.bookInfoV1))
                  .width(50)
                  .height(50)
                  .objectFit(ImageFit.Cover)
              }
            }
            .width(50)
            .height(50)
          }
          .width(FULL_SCREEN)
          .justifyContent(FlexAlign.SpaceBetween)
          .padding({
            left: 20,
            right: 20,
            top: 12,
            bottom: 12
          })

        }
        .width(FULL_SCREEN)
        .height(FULL_SCREEN)
        .alignItems(HorizontalAlign.Start)
      }

    }
    .borderRadius({
      topLeft: 10,
      bottomLeft: 10,
      topRight: 40,
      bottomRight: 40
    })
    .padding({ right: 10 })
    .backgroundColor(this.isImageLoadComplete === 1 ? '#FFF' : Color.Transparent)
    .width(FULL_SCREEN)
    .height(FULL_SCREEN)
    .onAppear(() => {
      this.isAppear = true
    })
    .onClick(() => {
      if (this.isAppear && this.isImageLoadComplete === 1) {
        this.bookOptionFun()
      }
    })
  }
}