import 'dart:math';
import 'package:flutter/material.dart';

import '../component/dead_piece.dart';
import '../component/piece.dart';
import '../component/square.dart';
import '../helper/helper.dart';


class PlayWithComputer extends StatefulWidget {
  PlayWithComputer({super.key});

  @override
  State<PlayWithComputer> createState() => _PlayWithComputerState();
}

class _PlayWithComputerState extends State<PlayWithComputer> {
  late List<List<ChessPiece?>> board;

  ChessPiece? selectedPiece;
  int selectedRow = -1;
  int selectedCol = -1;
  List<List<int>> validMoves = [];

  List<ChessPiece> whitePieceTaken = [];
  List<ChessPiece> blackPieceTaken = [];

  bool isWhiteTurn = true;
  List<int> whiteKingPosition = [7, 4];
  List<int> blackKingPosition = [0, 4];
  bool checkStatus = false;

  // New for computer mode
  bool vsComputer = true; // whether playing vs computer
  bool computerIsWhite = false; // if false → computer plays black

  @override
  void initState() {
    super.initState();
    _initializeBoard();
  }

  void _initializeBoard() {
    List<List<ChessPiece?>> newBoard = List.generate(
      8,
      (index) => List.generate(8, (index) => null),
    );

    // Pawn placement
    for (int i = 0; i < 8; i++) {
      newBoard[1][i] = ChessPiece(
        type: ChessPieceType.pawn,
        isWhite: false,
        imagePath: 'lib/images/white-pawn.png',
      );
      newBoard[6][i] = ChessPiece(
        type: ChessPieceType.pawn,
        isWhite: true,
        imagePath: 'lib/images/white-pawn.png',
      );
    }

    // Rooks
    newBoard[0][0] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: false,
      imagePath: 'lib/images/white-rook.png',
    );
    newBoard[0][7] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: false,
      imagePath: 'lib/images/white-rook.png',
    );
    newBoard[7][0] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: true,
      imagePath: 'lib/images/white-rook.png',
    );
    newBoard[7][7] = ChessPiece(
      type: ChessPieceType.rook,
      isWhite: true,
      imagePath: 'lib/images/white-rook.png',
    );

    // Knights
    newBoard[0][1] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: false,
      imagePath: 'lib/images/white-knight.png',
    );
    newBoard[0][6] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: false,
      imagePath: 'lib/images/white-knight.png',
    );
    newBoard[7][1] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: true,
      imagePath: 'lib/images/white-knight.png',
    );
    newBoard[7][6] = ChessPiece(
      type: ChessPieceType.knight,
      isWhite: true,
      imagePath: 'lib/images/white-knight.png',
    );

    // Bishops
    newBoard[0][2] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: false,
      imagePath: 'lib/images/white-bishop.png',
    );
    newBoard[0][5] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: false,
      imagePath: 'lib/images/white-bishop.png',
    );
    newBoard[7][2] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: true,
      imagePath: 'lib/images/white-bishop.png',
    );
    newBoard[7][5] = ChessPiece(
      type: ChessPieceType.bishop,
      isWhite: true,
      imagePath: 'lib/images/white-bishop.png',
    );

    // Queens
    newBoard[0][3] = ChessPiece(
      type: ChessPieceType.queen,
      isWhite: false,
      imagePath: 'lib/images/white-queen.png',
    );
    newBoard[7][3] = ChessPiece(
      type: ChessPieceType.queen,
      isWhite: true,
      imagePath: 'lib/images/white-queen.png',
    );

    // Kings
    newBoard[0][4] = ChessPiece(
      type: ChessPieceType.king,
      isWhite: false,
      imagePath: 'lib/images/white-king.png',
    );
    newBoard[7][4] = ChessPiece(
      type: ChessPieceType.king,
      isWhite: true,
      imagePath: 'lib/images/white-king.png',
    );

    board = newBoard;
    whitePieceTaken.clear();
    blackPieceTaken.clear();
    whiteKingPosition = [7, 4];
    blackKingPosition = [0, 4];
    isWhiteTurn = true;
    checkStatus = false;
  }

  void pieceSelected(int row, int col) {
    // Prevent user move if it's computer's turn in vsComputer mode
    if (vsComputer && (isWhiteTurn == computerIsWhite)) {
      return;
    }

    setState(() {
      if (selectedPiece == null && board[row][col] != null) {
        if (board[row][col]!.isWhite == isWhiteTurn) {
          selectedPiece = board[row][col];
          selectedRow = row;
          selectedCol = col;
          validMoves = calculateRealValidMoves(row, col, selectedPiece, true);
          if (checkStatus) {
            validMoves = validMoves.where((move) {
              return simulatedMoveIsSafe(
                selectedPiece!,
                row,
                col,
                move[0],
                move[1],
              );
            }).toList();
          }
        }
      } else if (board[row][col] != null &&
          board[row][col]!.isWhite == selectedPiece?.isWhite) {
        selectedPiece = board[row][col];
        selectedRow = row;
        selectedCol = col;
        validMoves = calculateRealValidMoves(row, col, selectedPiece, true);
      } else if (selectedPiece != null &&
          validMoves.any((element) => element[0] == row && element[1] == col)) {
        movePiece(row, col);
      }
    });
  }

  List<List<int>> calculateRawValidMoves(int row, int col, ChessPiece? piece) {
    List<List<int>> candidateMoves = [];
    if (piece == null) return candidateMoves;

    int direction = piece.isWhite ? -1 : 1;
    switch (piece.type) {
      case ChessPieceType.pawn:
        if (isInBoard(row + direction, col) &&
            board[row + direction][col] == null) {
          candidateMoves.add([row + direction, col]);
        }
        if ((row == 1 && !piece.isWhite) || (row == 6 && piece.isWhite)) {
          if (isInBoard(row + 2 * direction, col) &&
              board[row + 2 * direction][col] == null) {
            candidateMoves.add([row + 2 * direction, col]);
          }
        }
        if (isInBoard(row + direction, col - 1) &&
            board[row + direction][col - 1] != null &&
            board[row + direction][col - 1]!.isWhite != piece.isWhite) {
          candidateMoves.add([row + direction, col - 1]);
        }
        if (isInBoard(row + direction, col + 1) &&
            board[row + direction][col + 1] != null &&
            board[row + direction][col + 1]!.isWhite != piece.isWhite) {
          candidateMoves.add([row + direction, col + 1]);
        }
        break;

      case ChessPieceType.rook:
        var directions = [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
        ];
        for (var d in directions) {
          int i = 1;
          while (true) {
            int newRow = row + i * d[0];
            int newCol = col + i * d[1];
            if (!isInBoard(newRow, newCol)) break;
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]);
              }
              break;
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;

      case ChessPieceType.knight:
        var knightMoves = [
          [-2, -1],
          [-2, 1],
          [-1, -2],
          [-1, 2],
          [1, -2],
          [1, 2],
          [2, -1],
          [2, 1],
        ];
        for (var m in knightMoves) {
          int newRow = row + m[0];
          int newCol = col + m[1];
          if (!isInBoard(newRow, newCol)) continue;
          if (board[newRow][newCol] != null) {
            if (board[newRow][newCol]!.isWhite != piece.isWhite) {
              candidateMoves.add([newRow, newCol]);
            }
            continue;
          }
          candidateMoves.add([newRow, newCol]);
        }
        break;

      case ChessPieceType.bishop:
        var directions = [
          [-1, -1],
          [-1, 1],
          [1, -1],
          [1, 1],
        ];
        for (var d in directions) {
          int i = 1;
          while (true) {
            int newRow = row + i * d[0];
            int newCol = col + i * d[1];
            if (!isInBoard(newRow, newCol)) break;
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]);
              }
              break;
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;

      case ChessPieceType.queen:
        var directions = [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
          [-1, -1],
          [-1, 1],
          [1, -1],
          [1, 1],
        ];
        for (var d in directions) {
          int i = 1;
          while (true) {
            int newRow = row + i * d[0];
            int newCol = col + i * d[1];
            if (!isInBoard(newRow, newCol)) break;
            if (board[newRow][newCol] != null) {
              if (board[newRow][newCol]!.isWhite != piece.isWhite) {
                candidateMoves.add([newRow, newCol]);
              }
              break;
            }
            candidateMoves.add([newRow, newCol]);
            i++;
          }
        }
        break;

      case ChessPieceType.king:
        var directions = [
          [-1, 0],
          [1, 0],
          [0, -1],
          [0, 1],
          [-1, -1],
          [-1, 1],
          [1, -1],
          [1, 1],
        ];
        for (var d in directions) {
          int newRow = row + d[0];
          int newCol = col + d[1];
          if (!isInBoard(newRow, newCol)) continue;
          if (board[newRow][newCol] != null) {
            if (board[newRow][newCol]!.isWhite != piece.isWhite) {
              candidateMoves.add([newRow, newCol]);
            }
            continue;
          }
          candidateMoves.add([newRow, newCol]);
        }
        break;
    }

    return candidateMoves;
  }

  List<List<int>> calculateRealValidMoves(
    int row,
    int col,
    ChessPiece? piece,
    bool checkSimulation,
  ) {
    List<List<int>> realValidMoves = [];
    List<List<int>> candidateMoves = calculateRawValidMoves(row, col, piece);

    if (checkSimulation) {
      for (var m in candidateMoves) {
        int endRow = m[0];
        int endCol = m[1];
        if (simulatedMoveIsSafe(piece!, row, col, endRow, endCol)) {
          realValidMoves.add(m);
        }
      }
    } else {
      realValidMoves = candidateMoves;
    }

    return realValidMoves;
  }

  void movePiece(int newRow, int newCol) {
    // Capture
    if (board[newRow][newCol] != null) {
      var captured = board[newRow][newCol]!;
      if (captured.isWhite) {
        whitePieceTaken.add(captured);
      } else {
        blackPieceTaken.add(captured);
      }
    }

    // King update
    if (selectedPiece!.type == ChessPieceType.king) {
      if (selectedPiece!.isWhite) {
        whiteKingPosition = [newRow, newCol];
      } else {
        blackKingPosition = [newRow, newCol];
      }
    }

    bool currentPlayerIsWhite = selectedPiece!.isWhite;

    // Move the piece
    board[newRow][newCol] = selectedPiece;
    board[selectedRow][selectedCol] = null;

    // Switch turn
    isWhiteTurn = !isWhiteTurn;

    setState(() {
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];
      checkStatus = isInCheck(isWhiteTurn);
    });

    bool opponentCheckmate = checkStatus && isCheckmate(isWhiteTurn);
    if (opponentCheckmate) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("CHECKMATE!"),
          content: Text(currentPlayerIsWhite ? "White wins!" : "Black wins!"),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                resetGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        ),
      );
    } else if (checkStatus) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Check!"), duration: Duration(seconds: 2)),
      );
    }

    // If playing vs computer, and now it's the computer’s turn → do random move
    if (vsComputer && (isWhiteTurn == computerIsWhite)) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _computerMakeRandomMove();
      });
    }
  }

  void _computerMakeRandomMove() {
    List<_CandidateMove> moves = [];

    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        ChessPiece? piece = board[r][c];
        if (piece != null && piece.isWhite == computerIsWhite) {
          List<List<int>> valids = calculateRealValidMoves(r, c, piece, true);
          for (var m in valids) {
            moves.add(
              _CandidateMove(fromRow: r, fromCol: c, toRow: m[0], toCol: m[1]),
            );
          }
        }
      }
    }

    if (moves.isEmpty) {
      // No legal moves → checkmate or stalemate
      return;
    }

    final rand = Random();
    final choice = moves[rand.nextInt(moves.length)];

    setState(() {
      ChessPiece? piece = board[choice.fromRow][choice.fromCol];
      // capture
      if (board[choice.toRow][choice.toCol] != null) {
        ChessPiece cap = board[choice.toRow][choice.toCol]!;
        if (cap.isWhite) {
          whitePieceTaken.add(cap);
        } else {
          blackPieceTaken.add(cap);
        }
      }
      // king update if needed
      if (piece != null && piece.type == ChessPieceType.king) {
        if (piece.isWhite) {
          whiteKingPosition = [choice.toRow, choice.toCol];
        } else {
          blackKingPosition = [choice.toRow, choice.toCol];
        }
      }
      board[choice.toRow][choice.toCol] = piece;
      board[choice.fromRow][choice.fromCol] = null;

      isWhiteTurn = !isWhiteTurn;
      selectedPiece = null;
      selectedRow = -1;
      selectedCol = -1;
      validMoves = [];
      checkStatus = isInCheck(isWhiteTurn);
    });

    bool opponentCheckmate = checkStatus && isCheckmate(isWhiteTurn);
    if (opponentCheckmate) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text("CHECKMATE!"),
          content: Text(
            computerIsWhite
                ? "Computer (White) wins!"
                : "Computer (Black) wins!",
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                resetGame();
              },
              child: const Text('Play Again'),
            ),
          ],
        ),
      );
    } else if (checkStatus) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Check!"), duration: Duration(seconds: 2)),
      );
    }
  }

  bool squareIsAttacked(int row, int col, bool byWhite) {
    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        ChessPiece? piece = board[r][c];
        if (piece != null && piece.isWhite == byWhite) {
          List<List<int>> moves = calculateRawValidMoves(r, c, piece);
          for (var m in moves) {
            if (m[0] == row && m[1] == col) {
              return true;
            }
          }
        }
      }
    }
    return false;
  }

  bool isInCheck(bool isWhite) {
    List<int> kingPos = isWhite ? whiteKingPosition : blackKingPosition;
    return squareIsAttacked(kingPos[0], kingPos[1], !isWhite);
  }

  bool simulatedMoveIsSafe(
    ChessPiece piece,
    int startRow,
    int startCol,
    int endRow,
    int endCol,
  ) {
    ChessPiece? originalDest = board[endRow][endCol];
    List<int>? originalKingPos;
    if (piece.type == ChessPieceType.king) {
      originalKingPos = piece.isWhite
          ? List.from(whiteKingPosition)
          : List.from(blackKingPosition);
      if (piece.isWhite) {
        whiteKingPosition = [endRow, endCol];
      } else {
        blackKingPosition = [endRow, endCol];
      }
    }

    board[endRow][endCol] = piece;
    board[startRow][startCol] = null;

    bool inCheck = isInCheck(piece.isWhite);

    board[startRow][startCol] = piece;
    board[endRow][endCol] = originalDest;

    if (piece.type == ChessPieceType.king && originalKingPos != null) {
      if (piece.isWhite) {
        whiteKingPosition = originalKingPos;
      } else {
        blackKingPosition = originalKingPos;
      }
    }

    return !inCheck;
  }

  bool isCheckmate(bool isWhite) {
    if (!isInCheck(isWhite)) return false;

    for (int r = 0; r < 8; r++) {
      for (int c = 0; c < 8; c++) {
        ChessPiece? piece = board[r][c];
        if (piece == null || piece.isWhite != isWhite) continue;
        List<List<int>> moves = calculateRealValidMoves(r, c, piece, true);
        for (var m in moves) {
          ChessPiece? original = board[m[0]][m[1]];
          List<int>? originalKingPos;
          if (piece.type == ChessPieceType.king) {
            originalKingPos = isWhite
                ? List.from(whiteKingPosition)
                : List.from(blackKingPosition);
            if (isWhite) {
              whiteKingPosition = [m[0], m[1]];
            } else {
              blackKingPosition = [m[0], m[1]];
            }
          }
          board[m[0]][m[1]] = piece;
          board[r][c] = null;

          bool stillInCheck = isInCheck(isWhite);

          board[r][c] = piece;
          board[m[0]][m[1]] = original;
          if (piece.type == ChessPieceType.king && originalKingPos != null) {
            if (isWhite) {
              whiteKingPosition = originalKingPos;
            } else {
              blackKingPosition = originalKingPos;
            }
          }

          if (!stillInCheck) return false;
        }
      }
    }

    return true;
  }

  void resetGame() {
    _initializeBoard();
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[400],
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: Text('Play With Computer'),
        elevation: 0,
        toolbarHeight: 40,
      ),
      body: Column(
        children: [
          // White pieces taken
          Expanded(
            child: GridView.builder(
              itemCount: whitePieceTaken.length,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemBuilder: (context, index) => DeadPieces(
                imagePath: whitePieceTaken[index].imagePath,
                isWhite: true,
              ),
            ),
          ),

          // Game Status
          Text(checkStatus ? 'check' : ''),

          // Chess Board
          Expanded(
            flex: 3,
            child: GridView.builder(
              itemCount: 8 * 8,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemBuilder: (context, index) {
                int row = index ~/ 8;
                int col = index % 8;
                bool isSelected = selectedRow == row && selectedCol == col;
                bool isValidMoveSquare = validMoves.any(
                  (pos) => pos[0] == row && pos[1] == col,
                );

                return Square(
                  isSelected: isSelected,
                  isWhite: isWhite(index),
                  piece: board[row][col],
                  isValidMoves: isValidMoveSquare,
                  onTap: () => pieceSelected(row, col),
                );
              },
            ),
          ),

          // Black pieces taken
          Expanded(
            child: GridView.builder(
              itemCount: blackPieceTaken.length,
              physics: NeverScrollableScrollPhysics(),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 8,
              ),
              itemBuilder: (context, index) => DeadPieces(
                imagePath: blackPieceTaken[index].imagePath,
                isWhite: false,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CandidateMove {
  final int fromRow, fromCol, toRow, toCol;
  _CandidateMove({
    required this.fromRow,
    required this.fromCol,
    required this.toRow,
    required this.toCol,
  });
}
