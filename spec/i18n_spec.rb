#!/usr/bin/env ruby
#    RubyRipperRemix - A secure ripper for Linux/BSD/OSX
#    Copyright (C) 2026  Masterisk-F
#
#    This file is part of RubyRipperRemix. RubyRipperRemix is free software: you can
#    redistribute it and/or modify it under the terms of the GNU General
#    Public License as published by the Free Software Foundation, either
#    version 3 of the License, or (at your option) any later version.
#
#    This program is distributed in the hope that it will be useful,
#    but WITHOUT ANY WARRANTY; without even the implied warranty of
#    MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
#    GNU General Public License for more details.
#
#    You should have received a copy of the GNU General Public License
#    along with this program.  If not, see <http://www.gnu.org/licenses/>

require 'gettext/po_parser'

describe "i18n POT template contract" do
  let(:pot_path) { File.expand_path('../po/rubyripper.pot', File.dirname(__FILE__)) }
  let(:raw_pot) { File.read(pot_path, :encoding => 'UTF-8') }
  let(:msgids) do
    po = GetText::PO.new
    GetText::POParser.new.parse_file(pot_path, po)
    po.map(&:msgid)
  end

  it "should contain all newly wrapped CLI msgids" do
    expected_cli_msgids = [
      "DISC INFO",
      "TRACK INFO",
      "Please type the number of your choice",
      "Please type the number of the data you wish to change",
      "Please type the number you wish to change",
      "Please type the number of the setting you wish to change",
      "Ripping progress (%s %%)",
      "Encoding progress (%s %%)",
      "WARNING: the provided configfile is not found.",
      "The default preferences are used instead."
    ]
    expected_cli_msgids.each do |msgid|
      expect(msgids).to include(msgid)
    end
  end

  it "should contain clean msgids for fixed GTK3 and Dependency strings" do
    expect(msgids).to include("Track names (%s track(s))")
    expect(msgids).to include("Length (%s)")
    expect(msgids).to include(
      "Libcdio-paranoia (cd-paranoia) can't handle offsets larger than 580 for \n" \
      "first (negative offset) and last (positive offset) track.\n" \
      "This option fills the rest with empty samples.\n" \
      "If disabled, the file will not have the correct size.\n" \
      "It is recommended to enable this option."
    )
    expect(msgids).to include("You won't have accurate Gnudb string calculation unless %s is installed.")
  end

  it "should not contain stray escape sequences extracted by rxgettext" do
    expect(raw_pot).not_to include('\\\\(')
    expect(raw_pot).not_to include('\\\\)')
    expect(raw_pot).not_to include("\\\\'")
    expect(raw_pot).not_to include('\\\\\n')
    msgids.each do |msgid|
      expect(msgid).not_to match(/\\['"()\n]/)
    end
  end
end
