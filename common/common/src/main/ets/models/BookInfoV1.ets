import { BookSceneModel } from '../models';
import { BookCharacterModel, BookQuestionModel } from 'common/src/main/ets/models/BookInfo';

//绘本下载状态
export enum BookDownloadState{
  NO_DOWNLOAD = 0,
  DOWNLOADED = 1,
  DOWNLOAD_FAIL = 2,
  DOWNLOADING = 3
}

/**
 * 绘本信息
 */
@Observed
export class BookInfoModelV1 {
  book_id: string = ''
  // @Trace
  title: string = ''
  // @Trace
  status: string = '' // 对应枚举类 BookStatus
  story: string = ''
  // @Trace
  create_time: string = '' //创建时间
  update_time: string = '' //更新时间

  themes: string = ''
  // @Trace
  themesKeys: string[] = [] // 这个属性的内容取自  themes 的 key

  country:string = ''
  lang:string = ''
  // @Trace
  cover: string = '' //封面
  age_range:string = ''
  type:string = ''  //绘本类型 dynamic - 动态绘本 ; common - 普通绘本
  isExactMatch: boolean = false //是否精准匹配 用于绘本搜索排序

  background_music: string = ''
  characters: BookCharacterModel[] = []
  // @Trace
  scenes: BookSceneModel[] = []
  questions: BookQuestionModel[] = []
  idempotency_key: string = ''

  // @Trace
  downloaded: number = 0 // 0: 非本地绘本  1：本地绘本  2：当次下载失败 3:下载中
  downloadedTime:number = 0 // 下载完成的时间
  // @Trace
  generateProgress: number = 0 // 绘本生成进度（本地模拟 0-100）
  // @Trace
  downloadProgress: number = 0 // 绘本资源下载进度（本地模拟 0-100）
  downloadNum: number = 0 // 需要下载的资源总数（用于计算下载速度用）
  // @Trace
  readCount: number = 0 //本地阅读频率
  // @Trace
  isSelected: boolean = false //是否被选中
  // @Trace
  bookDownloadCount:number = 0 //绘本被下载数量

  isPreset:number = 0 // 是否为预置的绘本

  summary: string = '' // 故事概要
  moral: string = ''// 教育意义/道德描述
  keywords: string[] = []
  emotions: string[] = []

}