/**
 * TennisPage Component
 *
 * This component displays ATP & WTA tennis player data with the following features:
 * - No artificial limits on data display (removed 100-item limit)
 * - Dynamic height virtual scrolling for optimal performance with large datasets
 * - Filtering by league (ATP/WTA)
 * - Search functionality
 * - Sorting by various statistics
 * - Annual and all-time period views
 *
 * Performance optimizations:
 * - Dynamic height virtual scrolling renders only visible items
 * - Memoized calculations for filtering and sorting
 * - Efficient data processing with useMemo and useCallback
 */

import React, { useState, useEffect, useMemo, useCallback, useTransition, useRef } from 'react';
import Select from 'react-select';
import { tennisApi } from '../services/api';
import type { TennisPlayerData, Player, YearlyRecord } from '../types';
import './TennisPage.css';

// 集計用関数（メモ化）
const sumStats = (
  records: { stats: Record<string, number | string | undefined> }[],
  keys: string[]
): Record<string, number> => {
  const result: Record<string, number> = {};
  keys.forEach((key) => {
    result[key] = records.reduce((sum, rec) => sum + (Number(rec.stats[key]) || 0), 0);
  });
  return result;
};

// 仮想スクロール用の設定
const ESTIMATED_ITEM_HEIGHT = 400; // 初期推定高さ
const WINDOW_SIZE = 15; // 一度にレンダリングするアイテム数（余裕を持って増加）

// 仮想スクロール用の型定義
type VirtualItem<T> = T & { index: number };

type AnnualItem = { player: Player; record: YearlyRecord };
type AllItem = { player: Player; sum: Record<string, number>; records: YearlyRecord[] };

// 高さ管理用の型
type HeightCache = {
  [key: string]: number;
};

const TennisPage: React.FC = () => {
  const [data, setData] = useState<TennisPlayerData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [selectedLeague, setSelectedLeague] = useState<string>('all');
  const [searchTerm, setSearchTerm] = useState('');
  const [sortKey, setSortKey] = useState<'name' | 'matches_won' | 'win_percentage'>('name');
  const [sortOrder, setSortOrder] = useState<'asc' | 'desc'>('desc');
  const [periodType, setPeriodType] = useState<'all' | 'annual'>('annual');
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});
  const [isPending, startTransition] = useTransition();
  const [scrollTop, setScrollTop] = useState(0);
  const [heightCache, setHeightCache] = useState<HeightCache>({});
  const containerRef = useRef<HTMLDivElement>(null);
  const itemRefs = useRef<{ [key: string]: HTMLDivElement | null }>({});

  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true);
        const tennisData = await tennisApi.getTennisData();
        setData(tennisData);
      } catch (err) {
        setError('データの取得に失敗しました');
        console.error('Error fetching tennis data:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  // 高さキャッシュを更新する関数
  const updateHeightCache = useCallback((key: string, height: number) => {
    setHeightCache((prev) => {
      if (prev[key] !== height) {
        return { ...prev, [key]: height };
      }
      return prev;
    });
  }, []);

  // アイテムの高さを取得する関数
  const getItemHeight = useCallback(
    (index: number, item: any): number => {
      const key =
        periodType === 'annual'
          ? `${item.player.player_identifier || item.player.id}_${item.record.year}_${index}`
          : `${item.player.player_identifier || item.player.id}_all_${index}`;

      return heightCache[key] || ESTIMATED_ITEM_HEIGHT;
    },
    [heightCache, periodType]
  );

  // アイテムの累積高さを計算する関数
  const getCumulativeHeight = useCallback(
    (index: number, list: any[]): number => {
      let totalHeight = 0;
      for (let i = 0; i < index; i++) {
        const item = list[i];
        if (item) {
          totalHeight += getItemHeight(i, item);
        }
      }
      return totalHeight;
    },
    [getItemHeight]
  );

  // プルダウン用オプション（メモ化）
  const leagueOptions = useMemo(
    () => [
      { value: 'all', label: 'すべて' },
      { value: 'ATP', label: 'ATP' },
      { value: 'WTA', label: 'WTA' },
    ],
    []
  );

  const sortKeyOptions = useMemo(
    () => [
      { value: 'name', label: '名前順' },
      { value: 'matches_won', label: '勝利数順' },
      { value: 'win_percentage', label: '勝率順' },
    ],
    []
  );

  const sortOrderOptions = useMemo(
    () => [
      { value: 'desc', label: '降順' },
      { value: 'asc', label: '昇順' },
    ],
    []
  );

  const periodTypeOptions = useMemo(
    () => [
      { value: 'annual', label: '年度ごと' },
      { value: 'all', label: '全期間合算' },
    ],
    []
  );

  // フィルタリングとソートされたデータをメモ化（遅延処理）
  const displayList = useMemo(() => {
    if (!data) return [];

    let filtered: any[] = [];

    if (periodType === 'annual') {
      // 年度ごと: 各年度ごとにカードを作成
      filtered = data.yearly_records
        .filter((record) => {
          const player = data.players.find((p) => p.id === record.player_id);
          if (!player) return false;
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          return true;
        })
        .map((record) => {
          const player = data.players.find((p) => p.id === record.player_id)!;
          return { player, record };
        });
    } else {
      // 全期間: 各選手の全年度合算
      filtered = data.players
        .filter((player) => {
          if (selectedLeague !== 'all' && player.sport?.code !== selectedLeague) return false;
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          return true;
        })
        .map((player) => {
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          const sum = sumStats(records, [
            'matches_won',
            'matches_lost',
            'win_percentage',
            'aces',
            'titles',
          ]);
          return {
            player,
            sum,
            records,
          };
        });
    }

    // ソート
    const sorted = filtered.sort((a, b) => {
      if (sortKey === 'name') {
        return a.player.name.localeCompare(b.player.name) * (sortOrder === 'asc' ? 1 : -1);
      } else {
        const aValue = Number(a.record?.stats?.[sortKey] || a.sum?.[sortKey]) || 0;
        const bValue = Number(b.record?.stats?.[sortKey] || b.sum?.[sortKey]) || 0;
        return (bValue - aValue) * (sortOrder === 'desc' ? 1 : -1);
      }
    });

    // すべてのデータを返す（制限なし）
    return sorted;
  }, [data, selectedLeague, searchTerm, sortKey, sortOrder, periodType]);

  // 仮想スクロール用の表示アイテムを計算（動的高さ対応）
  const visibleItems = useMemo(() => {
    if (!displayList.length) return [];

    // スクロール位置から表示開始インデックスを計算
    let startIndex = 0;
    let cumulativeHeight = 0;

    for (let i = 0; i < displayList.length; i++) {
      const itemHeight = getItemHeight(i, displayList[i]);
      if (cumulativeHeight + itemHeight > scrollTop) {
        startIndex = i;
        break;
      }
      cumulativeHeight += itemHeight;
    }

    // 表示終了インデックスを計算
    const containerHeight = 600; // コンテナの高さ
    let endIndex = startIndex;
    cumulativeHeight = getCumulativeHeight(startIndex, displayList);

    for (let i = startIndex; i < displayList.length; i++) {
      const itemHeight = getItemHeight(i, displayList[i]);
      if (cumulativeHeight > scrollTop + containerHeight + 200) {
        // 余裕を持って
        break;
      }
      endIndex = i + 1;
      cumulativeHeight += itemHeight;
    }

    // 最小表示数を保証
    endIndex = Math.max(endIndex, startIndex + WINDOW_SIZE);
    endIndex = Math.min(endIndex, displayList.length);

    return displayList.slice(startIndex, endIndex).map((item, index) => ({
      ...item,
      index: startIndex + index,
    }));
  }, [displayList, scrollTop, getItemHeight, getCumulativeHeight]);

  // スクロールハンドラー
  const handleScroll = useCallback((e: React.UIEvent<HTMLDivElement>) => {
    const scrollTop = e.currentTarget.scrollTop;
    setScrollTop(scrollTop);
  }, []);

  // コンテナの高さを計算（動的高さ対応）
  const containerHeight = useMemo(() => {
    if (!displayList.length) return 0;

    let totalHeight = 0;
    for (let i = 0; i < displayList.length; i++) {
      totalHeight += getItemHeight(i, displayList[i]);
    }
    return totalHeight;
  }, [displayList, getItemHeight]);

  const toggleExpand = useCallback((identifier: string) => {
    setExpanded((prev) => ({ ...prev, [identifier]: !prev[identifier] }));
  }, []);

  // アイテムの高さを測定する関数
  const measureItemHeight = useCallback(
    (key: string, element: HTMLDivElement | null) => {
      if (element) {
        const height = element.getBoundingClientRect().height;
        updateHeightCache(key, height);
      }
    },
    [updateHeightCache]
  );

  // アイテムのrefを設定する関数
  const setItemRef = useCallback(
    (key: string, element: HTMLDivElement | null) => {
      itemRefs.current[key] = element;
      if (element) {
        // 次のフレームで高さを測定（レンダリング完了後）
        requestAnimationFrame(() => {
          measureItemHeight(key, element);
        });
      }
    },
    [measureItemHeight]
  );

  const getStatLabel = useCallback((stat: string): string => {
    const labels: Record<string, string> = {
      matches_played: '試合数',
      matches_won: '勝利数',
      matches_lost: '敗戦数',
      win_percentage: '勝率',
      sets_won: 'セット勝利数',
      sets_lost: 'セット敗戦数',
      games_won: 'ゲーム勝利数',
      games_lost: 'ゲーム敗戦数',
      aces: 'エース',
      double_faults: 'ダブルフォルト',
      first_serve_percentage: 'ファーストサーブ率',
      first_serve_points_won: 'ファーストサーブポイント獲得数',
      second_serve_points_won: 'セカンドサーブポイント獲得数',
      break_points_converted: 'ブレークポイント獲得数',
      break_points_faced: 'ブレークポイント被獲得数',
      break_point_conversion_rate: 'ブレークポイント獲得率',
      service_games_won: 'サービスゲーム勝利数',
      return_games_won: 'リターンゲーム勝利数',
      tiebreaks_won: 'タイブレーク勝利数',
      tiebreaks_lost: 'タイブレーク敗戦数',
      titles: 'タイトル数',
      finals_reached: '決勝進出数',
      ranking_points: 'ランキングポイント',
      atp_ranking: 'ATPランキング',
      wta_ranking: 'WTAランキング',
    };
    return labels[stat] || stat;
  }, []);

  const renderStats = useCallback(
    (stats: Record<string, number | string | undefined>) => {
      const mainStats = [
        'matches_played',
        'matches_won',
        'matches_lost',
        'win_percentage',
        'aces',
        'double_faults',
        'first_serve_percentage',
        'break_points_converted',
        'titles',
        'ranking_points',
      ];
      return (
        <div className="stats-container">
          <div className="stat-section">
            <div className="stats-grid">
              {mainStats
                .filter((stat) => stats[stat] !== undefined)
                .map((stat) => (
                  <div key={stat} className="stat-item">
                    <span className="stat-label">{getStatLabel(stat)}:</span>
                    <span className="stat-value">{stats[stat]}</span>
                  </div>
                ))}
            </div>
          </div>
        </div>
      );
    },
    [getStatLabel]
  );

  // 年度ごとモードのカード（メモ化）
  const renderAnnualCard = useCallback(
    (item: VirtualItem<AnnualItem>) => {
      const { player, record } = item;
      return (
        <div className="player-card" role="article">
          <div className="player-header">
            <h3 className="player-name">{player.name}</h3>
          </div>
          <div className="player-info">
            <div className="info-row">
              <span className="label">ポジション:</span>
              <span className="value">{player.position}</span>
            </div>
            <div className="info-row">
              <span className="label">生年月日:</span>
              <span className="value">
                {new Date(player.birth_date).toLocaleDateString('ja-JP')}
              </span>
            </div>
            {player.height && (
              <div className="info-row">
                <span className="label">身長:</span>
                <span className="value">{player.height}cm</span>
              </div>
            )}
            {player.weight && (
              <div className="info-row">
                <span className="label">体重:</span>
                <span className="value">{player.weight}kg</span>
              </div>
            )}
          </div>
          <div className="league-info">
            <div className="league-section">
              <h4 className="league-title">{player.sport?.name}</h4>
              {player.current_team && (
                <div className="team-info">
                  <span className="team-name">{player.current_team.name}</span>
                  <span className="team-conference">({player.current_team.conference})</span>
                </div>
              )}
            </div>
          </div>
          <div className="recent-stats">
            <h4>{record.year}年 成績</h4>
            {renderStats(record.stats)}
          </div>
        </div>
      );
    },
    [renderStats]
  );

  // 全期間モードのカード（メモ化）
  const renderAllCard = useCallback(
    (item: VirtualItem<AllItem>) => {
      const { player, sum, records } = item;
      const identifier = player.player_identifier || `single_${player.id}`;
      const isExpanded = expanded[identifier];
      return (
        <div className="player-card" role="article">
          <div className="player-header">
            <h3 className="player-name">{player.name}</h3>
          </div>
          <div className="player-info">
            <div className="info-row">
              <span className="label">ポジション:</span>
              <span className="value">{player.position}</span>
            </div>
            <div className="info-row">
              <span className="label">生年月日:</span>
              <span className="value">
                {new Date(player.birth_date).toLocaleDateString('ja-JP')}
              </span>
            </div>
            {player.height && (
              <div className="info-row">
                <span className="label">身長:</span>
                <span className="value">{player.height}cm</span>
              </div>
            )}
            {player.weight && (
              <div className="info-row">
                <span className="label">体重:</span>
                <span className="value">{player.weight}kg</span>
              </div>
            )}
          </div>
          <div className="league-info">
            <div className="league-section">
              <h4 className="league-title">{player.sport?.name}</h4>
              {player.current_team && (
                <div className="team-info">
                  <span className="team-name">{player.current_team.name}</span>
                  <span className="team-conference">({player.current_team.conference})</span>
                </div>
              )}
            </div>
          </div>
          <div className="recent-stats">
            <h4>全期間合算成績</h4>
            {renderStats(sum)}
            <button className="expand-btn" onClick={() => toggleExpand(identifier)}>
              {isExpanded ? '年度別成績を折りたたむ' : '年度別成績を表示'}
            </button>
            {isExpanded && (
              <div className="yearly-records-list">
                {Array.isArray(records) &&
                  records.map((rec: YearlyRecord) => (
                    <div key={rec.year} className="yearly-record">
                      <h5>{rec.year}年</h5>
                      {renderStats(rec.stats)}
                    </div>
                  ))}
              </div>
            )}
          </div>
        </div>
      );
    },
    [renderStats, expanded, toggleExpand]
  );

  if (loading) {
    return (
      <div className="loading-container">
        <div className="loading-spinner"></div>
        <div className="loading-text">データを読み込み中...</div>
      </div>
    );
  }

  if (error) {
    return <div className="error">{error}</div>;
  }

  return (
    <div className="tennis-page">
      <div className="page-header">
        <h1>ATP & WTA 選手データベース</h1>
        <p>ATPとWTAの選手データを一覧で確認できます。</p>
      </div>

      <div className="controls">
        <div className="filter-section">
          <label htmlFor="league-filter">リーグ:</label>
          <div style={{ minWidth: 120, zIndex: 10 }}>
            <Select
              inputId="league-filter"
              options={leagueOptions}
              value={leagueOptions.find((opt) => opt.value === selectedLeague)}
              onChange={(opt) => {
                startTransition(() => {
                  setSelectedLeague(opt ? (opt.value as string) : 'all');
                });
              }}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
        </div>

        <div className="search-section">
          <label htmlFor="player-search">選手名検索:</label>
          <input
            id="player-search"
            type="text"
            className="player-search-input"
            value={searchTerm}
            onChange={(e) => {
              startTransition(() => {
                setSearchTerm(e.target.value);
              });
            }}
            placeholder="選手名を入力..."
          />
        </div>

        <div className="sort-section" style={{ display: 'flex', alignItems: 'center', gap: '8px' }}>
          <label htmlFor="sort-key" style={{ marginRight: 4 }}>
            ソート:
          </label>
          <div style={{ minWidth: 140, zIndex: 10 }}>
            <Select
              inputId="sort-key"
              options={sortKeyOptions}
              value={sortKeyOptions.find((opt) => opt.value === sortKey)}
              onChange={(opt) => {
                startTransition(() => {
                  setSortKey(
                    opt ? (opt.value as 'name' | 'matches_won' | 'win_percentage') : 'name'
                  );
                });
              }}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
          <div style={{ minWidth: 90, zIndex: 10 }}>
            <Select
              inputId="sort-order"
              options={sortOrderOptions}
              value={sortOrderOptions.find((opt) => opt.value === sortOrder)}
              onChange={(opt) => {
                startTransition(() => {
                  setSortOrder(opt ? (opt.value as 'asc' | 'desc') : 'desc');
                });
              }}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
        </div>

        <div className="period-section">
          <label htmlFor="period-type">期間:</label>
          <div style={{ minWidth: 120, zIndex: 10 }}>
            <Select
              inputId="period-type"
              options={periodTypeOptions}
              value={periodTypeOptions.find((opt) => opt.value === periodType)}
              onChange={(opt) => {
                startTransition(() => {
                  setPeriodType(opt ? (opt.value as 'all' | 'annual') : 'annual');
                });
              }}
              isSearchable={false}
              styles={{ menu: (base) => ({ ...base, zIndex: 20 }) }}
            />
          </div>
        </div>
      </div>

      {isPending && (
        <div className="pending-indicator">
          <div className="pending-spinner"></div>
          <span>フィルタリング中...</span>
        </div>
      )}

      <div className="stats-summary">
        <div className="stat-item">
          <span className="stat-label">
            {periodType === 'annual' ? '年度別成績数' : 'ユニーク選手'}
          </span>
          <span className="stat-number">{displayList.length}</span>
        </div>
        {displayList.length > 100 && (
          <div className="stat-item">
            <span className="stat-label">動的高さ仮想スクロール</span>
            <span className="stat-number">有効</span>
          </div>
        )}
      </div>

      {displayList.length > 1000 && (
        <div className="performance-notice">
          <p>大量のデータを処理中です。動的高さ仮想スクロールにより最適化されています。</p>
        </div>
      )}

      <div
        className="players-grid"
        ref={containerRef}
        onScroll={handleScroll}
        style={{
          height: '600px',
          overflowY: 'auto',
          position: 'relative',
        }}
      >
        <div style={{ height: containerHeight, position: 'relative' }}>
          {visibleItems.map((item) => {
            const top = getCumulativeHeight(item.index, displayList);
            // 安定したキーを生成
            const stableKey =
              periodType === 'annual'
                ? `${item.player.player_identifier || item.player.id}_${item.record.year}_${item.index}`
                : `${item.player.player_identifier || item.player.id}_all_${item.index}`;

            return (
              <div
                key={stableKey}
                ref={(element) => setItemRef(stableKey, element)}
                style={{
                  position: 'absolute',
                  top: top,
                  left: 0,
                  right: 0,
                }}
              >
                {periodType === 'annual'
                  ? renderAnnualCard(item as VirtualItem<AnnualItem>)
                  : renderAllCard(item as VirtualItem<AllItem>)}
              </div>
            );
          })}
        </div>
      </div>

      {displayList.length === 0 && (
        <div className="no-results">条件に一致する選手が見つかりませんでした。</div>
      )}
    </div>
  );
};

export default TennisPage;
