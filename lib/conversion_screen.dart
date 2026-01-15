import 'package:flutter/material.dart';
import 'home_screen.dart';

class ConversionScreen extends StatefulWidget {
  final ConversionCategory category;

  ConversionScreen({required this.category});

  @override
  _ConversionScreenState createState() => _ConversionScreenState();
}

class _ConversionScreenState extends State<ConversionScreen> {
  TextEditingController _inputController = TextEditingController();
  double _inputValue = 0.0;
  double _outputValue = 0.0;
  
  Unit? _selectedFromUnit;
  Unit? _selectedToUnit;
  
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    if (widget.category.units.isNotEmpty) {
      _selectedFromUnit = widget.category.units[0];
      _selectedToUnit = widget.category.units[1];
    }
    
    _inputController.addListener(_onInputChanged);
  }

  void _onInputChanged() {
    final text = _inputController.text;
    if (text.isEmpty) {
      setState(() {
        _inputValue = 0.0;
        _outputValue = 0.0;
        _errorMessage = '';
      });
      return;
    }

    final value = double.tryParse(text);
    if (value == null) {
      setState(() {
        _errorMessage = 'Введите число';
      });
      return;
    }

    setState(() {
      _inputValue = value;
      _errorMessage = '';
      _convert();
    });
  }

  void _convert() {
    if (_selectedFromUnit == null || _selectedToUnit == null) {
      return;
    }

    if (widget.category.name == 'Температура') {
      _convertTemperature();
      return;
    }

    try {
      final fromFactor = _selectedFromUnit!.factor;
      final toFactor = _selectedToUnit!.factor;
      
      if (fromFactor == 0) {
        throw Exception('Деление на ноль');
      }
      
      final baseValue = _inputValue / fromFactor;
      _outputValue = baseValue * toFactor;
    } catch (e) {
      setState(() {
        _errorMessage = 'Ошибка конвертации';
        _outputValue = 0.0;
      });
    }
  }

  void _convertTemperature() {
    final from = _selectedFromUnit!.symbol;
    final to = _selectedToUnit!.symbol;
    final value = _inputValue;

    try {
      double celsius;
      switch (from) {
        case '°C':
          celsius = value;
          break;
        case '°F':
          celsius = (value - 32) * 5 / 9;
          break;
        case 'K':
          celsius = value - 273.15;
          break;
        default:
          celsius = value;
      }

      switch (to) {
        case '°C':
          _outputValue = celsius;
          break;
        case '°F':
          _outputValue = (celsius * 9 / 5) + 32;
          break;
        case 'K':
          _outputValue = celsius + 273.15;
          break;
        default:
          _outputValue = celsius;
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Ошибка конвертации температуры';
      });
    }
  }

  void _swapUnits() {
    setState(() {
      final temp = _selectedFromUnit;
      _selectedFromUnit = _selectedToUnit;
      _selectedToUnit = temp;
      _convert();
    });
  }

  void _addDigit(String digit) {
    setState(() {
      if (_inputController.text == '0') {
        _inputController.text = digit;
      } else {
        _inputController.text += digit;
      }
    });
  }

  void _clear() {
    setState(() {
      _inputController.clear();
      _inputValue = 0.0;
      _outputValue = 0.0;
      _errorMessage = '';
    });
  }

  void _backspace() {
    setState(() {
      if (_inputController.text.isNotEmpty) {
        _inputController.text = _inputController.text.substring(
          0, 
          _inputController.text.length - 1
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.category.name),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFFF3E5F5),
              Color(0xFFE1BEE7),
            ],
          ),
        ),
        child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            Card(
                color: Colors.white,
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButton<Unit>(
                            value: _selectedFromUnit,
                            isExpanded: true,
                            items: widget.category.units.map((unit) {
                              return DropdownMenuItem<Unit>(
                                value: unit,
                                child: Text('${unit.name} (${unit.symbol})'),
                              );
                            }).toList(),
                            onChanged: (Unit? newValue) {
                              setState(() {
                                _selectedFromUnit = newValue;
                                _convert();
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: TextField(
                            controller: _inputController,
                            keyboardType: TextInputType.numberWithOptions(decimal: true),
                            decoration: InputDecoration(
                              border: OutlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF9C27B0)),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderSide: BorderSide(color: Color(0xFF9C27B0), width: 2),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              labelText: 'Введите значение',
                              labelStyle: TextStyle(color: Color(0xFF9C27B0)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    SizedBox(height: 16),
                    
                    Container(
                      decoration: BoxDecoration(
                        color: Color(0xFF9C27B0),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        icon: Icon(Icons.swap_vert, size: 32, color: Colors.white),
                      onPressed: _swapUnits,
                      ),
                    ),
                    
                    SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButton<Unit>(
                            value: _selectedToUnit,
                            isExpanded: true,
                            items: widget.category.units.map((unit) {
                              return DropdownMenuItem<Unit>(
                                value: unit,
                                child: Text('${unit.name} (${unit.symbol})'),
                              );
                            }).toList(),
                            onChanged: (Unit? newValue) {
                              setState(() {
                                _selectedToUnit = newValue;
                                _convert();
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              border: Border.all(color: Color(0xFF9C27B0), width: 2),
                              borderRadius: BorderRadius.circular(8),
                              color: Color(0xFFF3E5F5),
                            ),
                            child: Text(
                              _outputValue.toStringAsFixed(6).replaceAll(RegExp(r'\.?0+$'), ''),
                              style: TextStyle(
                                fontSize: 16,
                                color: Color(0xFF6A1B9A),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    
                    if (_errorMessage.isNotEmpty)
                      Padding(
                        padding: EdgeInsets.only(top: 16),
                        child: Text(
                          _errorMessage,
                          style: TextStyle(color: Colors.red),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            
            SizedBox(height: 20),
            
            Expanded(
              child: GridView.count(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                childAspectRatio: 1.5,
                children: [
                  _buildDigitButton('1'),
                  _buildDigitButton('2'),
                  _buildDigitButton('3'),
                  
                  _buildDigitButton('4'),
                  _buildDigitButton('5'),
                  _buildDigitButton('6'),
                  
                  _buildDigitButton('7'),
                  _buildDigitButton('8'),
                  _buildDigitButton('9'),
                  
                  _buildActionButton('C', _clear, Color(0xFFE91E63)),
                  _buildDigitButton('0'),
                  _buildDigitButton('.'),
                  
                  _buildActionButton('←', _backspace, Color(0xFFAB47BC)),
                ],
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildDigitButton(String digit) {
    return ElevatedButton(
      onPressed: () => _addDigit(digit),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Color(0xFF9C27B0),
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        digit,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildActionButton(String text, VoidCallback onPressed, Color color) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.w600,
          color: Colors.white,
        ),
      ),
    );
  }

  @override
  void dispose() {
    _inputController.dispose();
    super.dispose();
  }
}