import React, { useState, useEffect } from 'react';
import Select from 'react-select';
import { nflApi } from '../services/api';
import type { NFLPlayerData, Player, YearlyRecord } from '../types';
import './FootballPage.css';

// 集計用関数
type StatValue = number | string | undefined;
const sumStats = (
  records: { stats: Record<string, StatValue> }[],
  keys: string[]
): Record<string, StatValue> => {
  const result: Record<string, StatValue> = {};
  keys.forEach((key) => {
    result[key] = records.reduce((sum, rec) => sum + (Number(rec.stats[key]) || 0), 0);
  });
  return result;
};

const FootballPage: React.FC = (): React.JSX.Element => {
  const [data, setData] = useState<NFLPlayerData | null>(null);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);
  const [selectedConference, setSelectedConference] = useState<string>('all');
  const [searchTerm, setSearchTerm] = useState('');
  const [sortKey, setSortKey] = useState<
    'name' | 'passing_yards' | 'rushing_yards' | 'receiving_yards' | 'tackles'
  >('name');
  const [sortOrder, setSortOrder] = useState<'asc' | 'desc'>('desc');
  const [periodType, setPeriodType] = useState<'all' | 'annual'>('annual');
  const [expanded, setExpanded] = useState<Record<string, boolean>>({});

  useEffect(() => {
    const fetchData = async () => {
      try {
        setLoading(true);
        const footballData = await nflApi.getFootballData();
        setData(footballData);
      } catch (err) {
        setError('データの取得に失敗しました');
        console.error('Error fetching football data:', err);
      } finally {
        setLoading(false);
      }
    };
    fetchData();
  }, []);

  // プルダウン用オプション
  const conferenceOptions = [
    { value: 'all', label: 'すべて' },
    { value: 'AFC', label: 'AFC' },
    { value: 'NFC', label: 'NFC' },
  ];
  const sortKeyOptions = [
    { value: 'name', label: '名前順' },
    { value: 'passing_yards', label: 'パス獲得ヤード順' },
    { value: 'rushing_yards', label: 'ラッシュ獲得ヤード順' },
    { value: 'receiving_yards', label: 'レシーブ獲得ヤード順' },
    { value: 'tackles', label: 'タックル数順' },
  ];
  const sortOrderOptions = [
    { value: 'desc', label: '降順' },
    { value: 'asc', label: '昇順' },
  ];
  const periodTypeOptions = [
    { value: 'annual', label: '年度ごと' },
    { value: 'all', label: '全期間合算' },
  ];

  // 年度ごと or 全期間で表示するデータを作成
  let displayList:
    | { player: Player; record: YearlyRecord }[]
    | { player: Player; sum: Record<string, StatValue>; records: YearlyRecord[] }[] = [];
  if (data) {
    if (periodType === 'annual') {
      // 年度ごと: 各年度ごとにカードを作成
      displayList = data.yearly_records
        .filter((record) => {
          const player = data.players.find((p) => p.id === record.player_id);
          if (!player) return false;
          if (selectedConference !== 'all') {
            const team = data.teams.find((t) => t.id === record.team_id);
            if (!team || team.conference !== selectedConference) return false;
          }
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          // フィルタ: 各統計でゲーム数1以上
          if (!record.games_played || Number(record.games_played) < 1) return false;
          return true;
        })
        .map((record) => {
          const player = data.players.find((p) => p.id === record.player_id)!;
          return { player, record };
        });
      // ソート
      displayList.sort((a, b) => {
        if (sortKey === 'name') {
          return a.player.name.localeCompare(b.player.name) * (sortOrder === 'asc' ? 1 : -1);
        } else {
          const aValue = Number(a.record.stats[sortKey]) || 0;
          const bValue = Number(b.record.stats[sortKey]) || 0;
          return (bValue - aValue) * (sortOrder === 'desc' ? 1 : -1);
        }
      });
    } else {
      // 全期間: 各選手の全年度合算
      displayList = data.players
        .filter((player) => {
          if (selectedConference !== 'all') {
            const records = data.yearly_records.filter((r) => r.player_id === player.id);
            const hasConferenceRecord = records.some((r) => {
              const team = data.teams.find((t) => t.id === r.team_id);
              return team && team.conference === selectedConference;
            });
            if (!hasConferenceRecord) return false;
          }
          if (!player.name.toLowerCase().includes(searchTerm.toLowerCase())) return false;
          // 合算値でフィルタ
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          if (records.length === 0) return false;
          return true;
        })
        .map((player) => {
          const records = data.yearly_records.filter((r) => r.player_id === player.id);
          const sum = sumStats(records, [
            'passing_yards',
            'passing_touchdowns',
            'passing_interceptions',
            'rushing_yards',
            'rushing_touchdowns',
            'receiving_yards',
            'receiving_touchdowns',
            'tackles',
            'sacks',
            'interceptions',
            'games_played',
          ]);
          return {
            player,
            sum,
            records,
          };
        });
      // ソート
      displayList.sort((a, b) => {
        if (sortKey === 'name') {
          return a.player.name.localeCompare(b.player.name) * (sortOrder === 'asc' ? 1 : -1);
        } else {
          const aValue = Number(a.sum[sortKey]) || 0;
          const bValue = Number(b.sum[sortKey]) || 0;
          return (bValue - aValue) * (sortOrder === 'desc' ? 1 : -1);
        }
      });
    }
  }

  const toggleExpand = (identifier: string) => {
    setExpanded((prev) => ({ ...prev, [identifier]: !prev[identifier] }));
  };

  const getStatLabel = (stat: string): string => {
    const labels: Record<string, string> = {
      games_played: '試合数',
      passing_yards: 'パス獲得ヤード',
      passing_touchdowns: 'パスタッチダウン',
      passing_interceptions: 'パスインターセプト',
      rushing_yards: 'ラッシュ獲得ヤード',
      rushing_touchdowns: 'ラッシュタッチダウン',
      receiving_yards: 'レシーブ獲得ヤード',
      receiving_touchdowns: 'レシーブタッチダウン',
      tackles: 'タックル',
      sacks: 'サック',
      interceptions: 'インターセプト',
      field_goals_made: 'フィールドゴール成功',
      field_goals_attempted: 'フィールドゴール試行',
      field_goal_percentage: 'フィールドゴール成功率',
      extra_points_made: 'エクストラポイント成功',
      extra_points_attempted: 'エクストラポイント試行',
      punting_yards: 'パントヤード',
      punt_returns: 'パントリターン',
      kickoff_returns: 'キックオフリターン',
      fumbles: 'ファンブル',
      fumbles_lost: 'ファンブルロスト',
    };
    return labels[stat] || stat;
  };

  const renderStats = (stats: Record<string, StatValue>) => {
    const passingStats = ['passing_yards', 'passing_touchdowns', 'passing_interceptions'];
    const rushingStats = ['rushing_yards', 'rushing_touchdowns'];
    const receivingStats = ['receiving_yards', 'receiving_touchdowns'];
    const defensiveStats = ['tackles', 'sacks', 'interceptions'];
    const kickingStats = [
      'field_goals_made',
      'field_goals_attempted',
      'field_goal_percentage',
      'extra_points_made',
      'extra_points_attempted',
    ];
    const otherStats = [
      'punting_yards',
      'punt_returns',
      'kickoff_returns',
      'fumbles',
      'fumbles_lost',
    ];

    const renderStatGroup = (title: string, statKeys: string[]) => {
      const validStats = statKeys.filter((key) => stats[key] !== undefined && stats[key] !== null);
      if (validStats.length === 0) return null;

      return (
        <div key={title} className="stat-group">
          <h4>{title}</h4>
          <div className="stat-grid">
            {validStats.map((key) => (
              <div key={key} className="stat-item">
                <span className="stat-label">{getStatLabel(key)}:</span>
                <span className="stat-value">{stats[key]}</span>
              </div>
            ))}
          </div>
        </div>
      );
    };

    return (
      <div className="stats-container">
        {renderStatGroup('パス', passingStats)}
        {renderStatGroup('ラッシュ', rushingStats)}
        {renderStatGroup('レシーブ', receivingStats)}
        {renderStatGroup('ディフェンス', defensiveStats)}
        {renderStatGroup('キック', kickingStats)}
        {renderStatGroup('その他', otherStats)}
      </div>
    );
  };

  const renderAnnualCard = (item: { player: Player; record: YearlyRecord }) => {
    const { player, record } = item;
    const team = data?.teams.find((t) => t.id === record.team_id);
    const identifier = `${player.id}-${record.year}`;

    return (
      <div key={identifier} className="player-card">
        <div className="card-header">
          <h3>{player.name}</h3>
          <div className="player-info">
            <span className="position">{player.position}</span>
            <span className="team">{team?.name || 'Unknown Team'}</span>
            <span className="year">{record.year}</span>
          </div>
        </div>
        <div className="card-content">
          {renderStats(record.stats)}
          <button className="expand-button" onClick={() => toggleExpand(identifier)}>
            {expanded[identifier] ? '詳細を隠す' : '詳細を表示'}
          </button>
          {expanded[identifier] && (
            <div className="expanded-content">
              <div className="player-details">
                <p>
                  <strong>身長:</strong> {player.height ? `${player.height}cm` : 'N/A'}
                </p>
                <p>
                  <strong>体重:</strong> {player.weight ? `${player.weight}kg` : 'N/A'}
                </p>
                <p>
                  <strong>誕生日:</strong> {new Date(player.birth_date).toLocaleDateString('ja-JP')}
                </p>
                <p>
                  <strong>試合数:</strong> {record.games_played || 'N/A'}
                </p>
              </div>
            </div>
          )}
        </div>
      </div>
    );
  };

  const renderAllCard = (item: {
    player: Player;
    sum: Record<string, StatValue>;
    records: YearlyRecord[];
  }) => {
    const { player, sum, records } = item;
    const identifier = `all-${player.id}`;

    return (
      <div key={identifier} className="player-card">
        <div className="card-header">
          <h3>{player.name}</h3>
          <div className="player-info">
            <span className="position">{player.position}</span>
            <span className="career">キャリア統計</span>
          </div>
        </div>
        <div className="card-content">
          {renderStats(sum)}
          <button className="expand-button" onClick={() => toggleExpand(identifier)}>
            {expanded[identifier] ? '詳細を隠す' : '詳細を表示'}
          </button>
          {expanded[identifier] && (
            <div className="expanded-content">
              <div className="player-details">
                <p>
                  <strong>身長:</strong> {player.height ? `${player.height}cm` : 'N/A'}
                </p>
                <p>
                  <strong>体重:</strong> {player.weight ? `${player.weight}kg` : 'N/A'}
                </p>
                <p>
                  <strong>誕生日:</strong> {new Date(player.birth_date).toLocaleDateString('ja-JP')}
                </p>
                <p>
                  <strong>総試合数:</strong> {sum.games_played || 'N/A'}
                </p>
              </div>
              <div className="yearly-breakdown">
                <h4>年度別統計</h4>
                {records.map((record) => {
                  const team = data?.teams.find((t) => t.id === record.team_id);
                  return (
                    <div key={record.id} className="yearly-record">
                      <h5>
                        {record.year} - {team?.name}
                      </h5>
                      {renderStats(record.stats)}
                    </div>
                  );
                })}
              </div>
            </div>
          )}
        </div>
      </div>
    );
  };

  if (loading) {
    return <div className="loading">データを読み込み中...</div>;
  }

  if (error) {
    return <div className="error">{error}</div>;
  }

  if (!data) {
    return <div className="error">データが見つかりません</div>;
  }

  return (
    <div className="football-page">
      <h1>NFL 選手統計</h1>

      <div className="controls">
        <div className="control-group">
          <label>カンファレンス:</label>
          <Select
            value={conferenceOptions.find((option) => option.value === selectedConference)}
            onChange={(option) => setSelectedConference(option?.value || 'all')}
            options={conferenceOptions}
            isSearchable={false}
            className="select-control"
          />
        </div>

        <div className="control-group">
          <label>検索:</label>
          <input
            type="text"
            value={searchTerm}
            onChange={(e) => setSearchTerm(e.target.value)}
            placeholder="選手名で検索..."
            className="search-input"
          />
        </div>

        <div className="control-group">
          <label>ソート:</label>
          <Select
            value={sortKeyOptions.find((option) => option.value === sortKey)}
            onChange={(option) => setSortKey((option?.value as any) || 'name')}
            options={sortKeyOptions}
            isSearchable={false}
            className="select-control"
          />
        </div>

        <div className="control-group">
          <label>順序:</label>
          <Select
            value={sortOrderOptions.find((option) => option.value === sortOrder)}
            onChange={(option) => setSortOrder((option?.value as any) || 'desc')}
            options={sortOrderOptions}
            isSearchable={false}
            className="select-control"
          />
        </div>

        <div className="control-group">
          <label>表示:</label>
          <Select
            value={periodTypeOptions.find((option) => option.value === periodType)}
            onChange={(option) => setPeriodType((option?.value as any) || 'annual')}
            options={periodTypeOptions}
            isSearchable={false}
            className="select-control"
          />
        </div>
      </div>

      <div className="stats-summary">
        <div className="summary-item">
          <span className="summary-label">選手数:</span>
          <span className="summary-value">{data.players.length}</span>
        </div>
        <div className="summary-item">
          <span className="summary-label">チーム数:</span>
          <span className="summary-value">{data.teams.length}</span>
        </div>
        <div className="summary-item">
          <span className="summary-label">記録数:</span>
          <span className="summary-value">{data.yearly_records.length}</span>
        </div>
      </div>

      <div className="players-grid">
        {displayList.map((item) =>
          periodType === 'annual'
            ? renderAnnualCard(item as { player: Player; record: YearlyRecord })
            : renderAllCard(
                item as { player: Player; sum: Record<string, StatValue>; records: YearlyRecord[] }
              )
        )}
      </div>

      {displayList.length === 0 && (
        <div className="no-results">条件に一致する選手が見つかりませんでした。</div>
      )}
    </div>
  );
};

export default FootballPage;
