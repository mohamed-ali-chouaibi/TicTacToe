import 'dart:math';
import 'game_types.dart';

enum AIStrategy {
  perfect,
  aggressive,
  defensive,
  random,
  smart,
}

class AIPlayer {
  static const int maxDepth = 9;
  static final Random _random = Random();
  
  static Move getBestMove(List<List<Player?>> board, Player aiPlayer) {
    AIStrategy strategy = _getRandomStrategy();
    
    switch (strategy) {
      case AIStrategy.perfect:
        return _getMinMaxMove(board, aiPlayer);
      case AIStrategy.aggressive:
        return _getAggressiveMove(board, aiPlayer);
      case AIStrategy.defensive:
        return _getDefensiveMove(board, aiPlayer);
      case AIStrategy.random:
        return _getRandomMove(board);
      case AIStrategy.smart:
        return _getSmartMove(board, aiPlayer);
    }
  }
  
  static AIStrategy _getRandomStrategy() {
    int rand = _random.nextInt(100);
    
    if (rand < 30) return AIStrategy.perfect;
    if (rand < 50) return AIStrategy.smart;
    if (rand < 70) return AIStrategy.aggressive;
    if (rand < 85) return AIStrategy.defensive;
    return AIStrategy.random;
  }
  
  static Move _getMinMaxMove(List<List<Player?>> board, Player aiPlayer) {
    Player humanPlayer = aiPlayer == Player.x ? Player.o : Player.x;
    
    int bestScore = -1000;
    Move bestMove = Move(-1, -1);
    
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == null) {
          board[i][j] = aiPlayer;
          
          int score = minimax(board, 0, false, aiPlayer, humanPlayer, -1000, 1000);
          
          board[i][j] = null;
          if (score > bestScore) {
            bestScore = score;
            bestMove = Move(i, j);
          }
        }
      }
    }
    
    return bestMove;
  }
  
  static Move _getAggressiveMove(List<List<Player?>> board, Player aiPlayer) {
    Player humanPlayer = aiPlayer == Player.x ? Player.o : Player.x;
    
    Move winMove = _findWinningMove(board, aiPlayer);
    if (winMove.row != -1) return winMove;
    
    if (_random.nextInt(100) < 70) {
      Move blockMove = _findWinningMove(board, humanPlayer);
      if (blockMove.row != -1) return blockMove;
    }
    
    return _getStrategicMove(board, prioritizeCenter: true);
  }
  
  static Move _getDefensiveMove(List<List<Player?>> board, Player aiPlayer) {
    Player humanPlayer = aiPlayer == Player.x ? Player.o : Player.x;
    
    Move blockMove = _findWinningMove(board, humanPlayer);
    if (blockMove.row != -1) return blockMove;
    
    if (_random.nextInt(100) < 60) {
      Move winMove = _findWinningMove(board, aiPlayer);
      if (winMove.row != -1) return winMove;
    }
    
    return _getStrategicMove(board, prioritizeCenter: false);
  }
  
  static Move _getSmartMove(List<List<Player?>> board, Player aiPlayer) {
    Player humanPlayer = aiPlayer == Player.x ? Player.o : Player.x;
    
    Move winMove = _findWinningMove(board, aiPlayer);
    if (winMove.row != -1) return winMove;
    
    if (_random.nextInt(100) < 80) {
      Move blockMove = _findWinningMove(board, humanPlayer);
      if (blockMove.row != -1) return blockMove;
    }
    
    return _getStrategicMove(board, prioritizeCenter: _random.nextBool());
  }
  
  static Move _getRandomMove(List<List<Player?>> board) {
    List<Move> availableMoves = [];
    
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == null) {
          availableMoves.add(Move(i, j));
        }
      }
    }
    
    if (availableMoves.isNotEmpty) {
      return availableMoves[_random.nextInt(availableMoves.length)];
    }
    
    return Move(-1, -1);
  }
  
  static Move _findWinningMove(List<List<Player?>> board, Player player) {
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == null) {
          board[i][j] = player;
          
          if (_checkWin(board, player)) {
            board[i][j] = null;
            return Move(i, j);
          }
          
          board[i][j] = null;
        }
      }
    }
    
    return Move(-1, -1);
  }
  
  static Move _getStrategicMove(List<List<Player?>> board, {required bool prioritizeCenter}) {
    List<Move> centerMoves = [];
    List<Move> cornerMoves = [];
    List<Move> edgeMoves = [];
    
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == null) {
          if (i == 1 && j == 1) {
            centerMoves.add(Move(i, j));
          } else if ((i == 0 || i == 2) && (j == 0 || j == 2)) {
            cornerMoves.add(Move(i, j));
          } else {
            edgeMoves.add(Move(i, j));
          }
        }
      }
    }
    
    if (prioritizeCenter && centerMoves.isNotEmpty) {
      return centerMoves[_random.nextInt(centerMoves.length)];
    }
    
    if (cornerMoves.isNotEmpty) {
      return cornerMoves[_random.nextInt(cornerMoves.length)];
    }
    
    if (!prioritizeCenter && centerMoves.isNotEmpty) {
      return centerMoves[_random.nextInt(centerMoves.length)];
    }
    
    if (edgeMoves.isNotEmpty) {
      return edgeMoves[_random.nextInt(edgeMoves.length)];
    }
    
    return Move(-1, -1);
  }
  
  static bool _checkWin(List<List<Player?>> board, Player player) {
    for (int i = 0; i < 3; i++) {
      if (board[i][0] == player && board[i][1] == player && board[i][2] == player) {
        return true;
      }
    }
    
    for (int i = 0; i < 3; i++) {
      if (board[0][i] == player && board[1][i] == player && board[2][i] == player) {
        return true;
      }
    }
    
    if (board[0][0] == player && board[1][1] == player && board[2][2] == player) {
      return true;
    }
    
    if (board[0][2] == player && board[1][1] == player && board[2][0] == player) {
      return true;
    }
    
    return false;
  }
  
  static int minimax(
    List<List<Player?>> board,
    int depth,
    bool isMaximizing,
    Player aiPlayer,
    Player humanPlayer,
    int alpha,
    int beta,
  ) {
    GameResult result = evaluateBoard(board, aiPlayer, humanPlayer);
    
    if (result != GameResult.ongoing) {
      return _getScore(result, depth);
    }
    
    if (isMaximizing) {
      int maxEval = -1000;
      
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (board[i][j] == null) {
            board[i][j] = aiPlayer;
            int eval = minimax(board, depth + 1, false, aiPlayer, humanPlayer, alpha, beta);
            board[i][j] = null;
            
            maxEval = eval > maxEval ? eval : maxEval;
            alpha = alpha > eval ? alpha : eval;
            
            if (beta <= alpha) {
              break;
            }
          }
        }
      }
      return maxEval;
    } else {
      int minEval = 1000;
      
      for (int i = 0; i < 3; i++) {
        for (int j = 0; j < 3; j++) {
          if (board[i][j] == null) {
            board[i][j] = humanPlayer;
            int eval = minimax(board, depth + 1, true, aiPlayer, humanPlayer, alpha, beta);
            board[i][j] = null;
            
            minEval = eval < minEval ? eval : minEval;
            beta = beta < eval ? beta : eval;
            
            if (beta <= alpha) {
              break;
            }
          }
        }
      }
      return minEval;
    }
  }
  
  static GameResult evaluateBoard(List<List<Player?>> board, Player aiPlayer, Player humanPlayer) {
    for (int i = 0; i < 3; i++) {
      if (board[i][0] != null && board[i][0] == board[i][1] && board[i][1] == board[i][2]) {
        return board[i][0] == aiPlayer ? GameResult.aiWins : GameResult.humanWins;
      }
    }
    
    for (int i = 0; i < 3; i++) {
      if (board[0][i] != null && board[0][i] == board[1][i] && board[1][i] == board[2][i]) {
        return board[0][i] == aiPlayer ? GameResult.aiWins : GameResult.humanWins;
      }
    }
    
    if (board[0][0] != null && board[0][0] == board[1][1] && board[1][1] == board[2][2]) {
      return board[0][0] == aiPlayer ? GameResult.aiWins : GameResult.humanWins;
    }
    
    if (board[0][2] != null && board[0][2] == board[1][1] && board[1][1] == board[2][0]) {
      return board[0][2] == aiPlayer ? GameResult.aiWins : GameResult.humanWins;
    }
    
    bool isFull = true;
    for (int i = 0; i < 3; i++) {
      for (int j = 0; j < 3; j++) {
        if (board[i][j] == null) {
          isFull = false;
          break;
        }
      }
    }
    
    return isFull ? GameResult.draw : GameResult.ongoing;
  }
  
  static int _getScore(GameResult result, int depth) {
    switch (result) {
      case GameResult.aiWins:
        return 10 - depth;
      case GameResult.humanWins:
        return depth - 10;
      case GameResult.draw:
        return 0;
      case GameResult.ongoing:
        return 0;
    }
  }
}

class Move {
  final int row;
  final int col;
  
  Move(this.row, this.col);
  
  @override
  String toString() => 'Move($row, $col)';
}

enum GameResult {
  aiWins,
  humanWins,
  draw,
  ongoing,
}