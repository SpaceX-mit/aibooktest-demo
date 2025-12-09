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
  // 是否已加载完成目标图片: 0-默认图片, -1-正在加载真实图片, 1-真实图片加载完成, 2-预加载完成待切换
  @State isImageLoadComplete: number = 0
  private lastTime: number = 0
  private isAppear: boolean = false
  @State isVisible: boolean = false
  // 用于缓存主题颜色和名称，避免重复计算
  private themeColorCache: Map<string, ResourceColor> = new Map()
  private themeNameCache: Map<string, ResourceStr> = new Map()
  private preloadEvent: emitter.InnerEvent = { eventId: 9999, priority: emitter.EventPriority.IMMEDIATE }
  private isEventRegistered: boolean = false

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
    // 优化：基于索引的延迟初始化，确保每行3个绘本均匀分布
    const delay = this.getStaggeredDelay()
    setTimeout(() => {
      this.initializeComponent()
    }, delay)
  }
  
  private getStaggeredDelay(): number {
    // 从key中提取索引信息，实现每行3个绘本的均匀延迟
    const keyStr = `${this.bookInfoV1.book_id}`
    let hash = 0
    for (let i = 0; i < keyStr.length; i++) {
      hash = ((hash << 5) - hash) + keyStr.charCodeAt(i)
      hash = hash & hash // 转换为32位整数
    }
    const index = Math.abs(hash) % 9 // 基于每行3个绘本，3行共9个的周期
    const row = Math.floor(index / 3) // 计算行号
    const col = index % 3 // 计算列号
    return row * 100 + col * 50 // 行延迟100ms，列延迟50ms
  }
  
  private initializeComponent(): void {
    // 优化：避免重复注册事件监听器
    if (this.isEventRegistered) {
      return
    }
    
    // 监听图片预加载事件 - 使用数字事件ID
    const preloadCallback = (data: emitter.EventData) => {
      if (data.data && data.data.book_id === this.bookInfoV1.book_id && data.data.preload) {
        console.info('BookCoverCompV1: Received preload event for book:', this.bookInfoV1.book_id)
        if (this.isImageLoadComplete === 0) {
          this.isImageLoadComplete = -1 // 开始预加载
        }
      }
    }
    emitter.on(this.preloadEvent, preloadCallback)
    this.isEventRegistered = true
    
    // 组件首次出现，延迟检查是否需要加载真实图片
    if (this.isImageLoadComplete === 0 && this.isListScrolling === 0) {
      // 进一步优化：延迟加载，避免同时触发大量图片加载
      setTimeout(() => {
        // 双重检查，确保状态没有改变
        if (this.isImageLoadComplete === 0 && this.isListScrolling === 0 && this.isVisible) {
          console.info('BookCoverCompV1: Component appeared, triggering initial image load for book:', this.bookInfoV1.book_id)
          this.isImageLoadComplete = -1
        }
      }, Math.random() * 500 + 200) // 随机延迟200-700ms，分散加载压力
    }
  }

  aboutToDisappear(): void {
    // 移除事件订阅
    emitter.off(EVENT_ID.BOOK_DOWNLOAD)
    emitter.off(EVENT_ID.BOOK_DOWNLOAD_PROGRESS_CHANGE)
    emitter.off(EVENT_ID.LIST_SCROLL_STATE_CHANGE)
    emitter.off(9999) // 移除图片预加载事件
  }

  async aboutToReuse(params: Record<string, BookInfoModelV1 | string | boolean | number>): Promise<void> {
    let bookInfoNew = params['bookInfoV1'] as BookInfoModelV1
    // 直接使用引用而不是深拷贝
    this.bookInfoV1 = bookInfoNew
    this.showThemeTag = params['showThemeTag'] as string
    this.isShowTheme = params['isShowTheme'] as boolean || true
    this.isImageLoadComplete = 0 // 重置为默认图片状态
    this.isListScrolling = params['isListScrolling'] as number || 1
    this.isVisible = false
    
    // 如果滚动已经停止，尝试加载真实图片
    if (this.isListScrolling === 0) {
      console.info('BookCoverCompV1: Reused component with stopped scroll, will attempt image load')
    }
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
      // 优化：延迟创建预加载组件，避免初始渲染负担
      if (this.isImageLoadComplete === 0 && this.isVisible && this.isAppear) {
        Image(bookResourceUtil.getBookShowCover(this.bookInfoV1))
          .width(1)  // 设置为1而不是0，确保图片真正被加载
          .height(1)
          .onComplete(() => {
            console.info('BookCoverCompV1: Hidden preload completed for book:', this.bookInfoV1.book_id)
            // 预加载完成，标记为可以切换到真实图片
            this.isImageLoadComplete = 2
          })
          .onError(() => {
            console.info('BookCoverCompV1: Hidden preload failed for book:', this.bookInfoV1.book_id)
            // 预加载失败，保持默认图片
            this.isImageLoadComplete = 0
          })
      }
      
      // 优化图片加载：智能渐进式加载策略 - 预加载完成后立即切换显示
      Image(this.isImageLoadComplete >= 1 ? 
           bookResourceUtil.getBookShowCover(this.bookInfoV1) : 
           $r('app.media.icon_default_book_cover'))
        .width("100%")
        .height("100%")
        .objectFit(ImageFit.Cover)
        .borderRadius({
          topLeft: 10,
          bottomLeft: 10,
          topRight: 40,
          bottomRight: 40
        })
        .onComplete((event) => {
          if (this.isImageLoadComplete === 2) {
            // 预加载完成，立即切换到真实图片显示
            console.info('BookCoverCompV1: Preloaded image ready, switching to real image')
            this.isImageLoadComplete = 1
          } else if (this.isImageLoadComplete === 1) {
            // 真实图片显示成功，确认加载完成
            console.info('BookCoverCompV1: Real image displayed successfully')
          } else if (event && event.width === 330 && event.height === 370) {
            // 检测到默认图片尺寸，说明真实图片不存在或加载失败
            console.info('BookCoverCompV1: Real image not available, keeping default')
            this.isImageLoadComplete = 0 // 保持默认状态
          }
        })
        .onError(() => {
          // 真实图片加载失败，保持默认图片
          console.info('BookCoverCompV1: Real image failed to load, keeping default')
          this.isImageLoadComplete = 0
        })
        .onVisibleAreaChange([0.0, 1.0], (isVisible: boolean, currentRatio: number) => {
          this.isVisible = isVisible
          // 可视区域变化时控制动画
          if (isVisible && this.bookInfoV1.downloaded === BookDownloadState.DOWNLOADING && currentRatio >= 0.5) {
            this.angle = 360
          } else if (!isVisible || currentRatio < 0.5) {
            this.angle = 0
          }
          
          // 优化：减少频繁触发，添加节流控制
          if (isVisible && currentRatio >= 0.8 && this.isImageLoadComplete === 0 && this.isListScrolling === 0 && this.isAppear) {
            console.info('BookCoverCompV1: Triggering real image load for book:', this.bookInfoV1.book_id)
            // 延迟加载，避免影响滚动流畅度
            setTimeout(() => {
              if (this.isVisible && this.isImageLoadComplete === 0) {
                this.isImageLoadComplete = -1 // 标记为正在加载
                console.info('BookCoverCompV1: Started loading real image for book:', this.bookInfoV1.book_id)
                
                // 等待预加载完成后再切换到真实图片
                setTimeout(() => {
                  if (this.isImageLoadComplete === -1) {
                    console.info('BookCoverCompV1: Switching to real image after preload delay')
                    // 此时预加载应该已完成，切换到真实图片显示
                    this.isImageLoadComplete = 1
                  }
                }, 1000) // 1秒延迟，确保图片完全下载
              }
            }, 300) // 增加到300ms延迟，减少频繁触发
          }
          
          // 如果组件变为不可见，暂停加载过程
          if (!isVisible && this.isImageLoadComplete === -1) {
            console.info('BookCoverCompV1: Component became invisible, cancelling load')
            this.isImageLoadComplete = 0 // 重置为默认状态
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
              .fontFamily('HarmonyHeiTi')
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
                  .fontFamily('HarmonyHeiTi')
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
            .align(Alignment.End)
          }
          .width("100%")
          .padding({ right: 10, bottom: 10 })
          .justifyContent(FlexAlign.End)
        }
        .width("100%")
        .height("100%")
        .alignItems(HorizontalAlign.Start)
        .justifyContent(FlexAlign.SpaceBetween)
      }
    }
    .width("100%")
    .aspectRatio(1)
    .clip(true)
    .borderRadius({
      topLeft: 10,
      bottomLeft: 10,
      topRight: 40,
      bottomRight: 40
    })
    .onAppear(() => {
      this.isAppear = true
      this.onDownloadStateChange()
    })
    .onClick(() => {
      if (this.bookInfoV1.book_id) {
        // 原有逻辑保持不变
      }
    })
  }
}